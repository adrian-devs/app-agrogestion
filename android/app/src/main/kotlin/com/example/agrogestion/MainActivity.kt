package com.example.agrogestion

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "agrogestion/network")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasInternet" -> result.success(internetNetworks().isNotEmpty())
                    // Servidor de monitoreo/login: por la red que SÍ tiene internet.
                    "httpRequest" -> request(call.arguments as? Map<*, *>, result, local = false)
                    // ESP32: por el Wi-Fi conectado (aunque no tenga internet).
                    "localRequest" -> request(call.arguments as? Map<*, *>, result, local = true)
                    // Por seguridad, deja el proceso sin red fija (versiones anteriores
                    // enlazaban toda la app a una red y eso se quedaba "pegado").
                    "unbindProcess" -> {
                        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                        cm.bindProcessToNetwork(null)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun connectivity() =
        getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager

    // Redes que realmente tienen internet (datos móviles o un Wi-Fi con
    // internet), en orden de preferencia: la red activa del sistema, luego los
    // Wi-Fi y al final el resto. El Wi-Fi del ESP32 NO cuenta: Android lo marca
    // como "sin internet".
    private fun internetNetworks(): List<Network> {
        val cm = connectivity()

        fun hasInternet(n: Network): Boolean {
            val caps = cm.getNetworkCapabilities(n) ?: return false
            return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) &&
                caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)
        }

        val result = mutableListOf<Network>()
        val active = cm.activeNetwork
        if (active != null && hasInternet(active)) result.add(active)

        @Suppress("DEPRECATION")
        val others = cm.allNetworks.filter { it != active && hasInternet(it) }
        result.addAll(others.sortedByDescending {
            cm.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        })
        return result
    }

    // Redes Wi-Fi conectadas (la del ESP32 no necesita tener internet).
    private fun wifiNetworks(): List<Network> {
        val cm = connectivity()
        @Suppress("DEPRECATION")
        return cm.allNetworks.filter {
            cm.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) == true
        }
    }

    // Cada petición elige la red EN ESE MOMENTO y la usa solo para esa
    // conexión. No se deja ninguna red fija para toda la app: así, al pasar del
    // Wi-Fi del ESP32 al Wi-Fi del aula (o a los datos móviles), nada queda
    // apuntando a una red que ya no existe.
    private fun request(args: Map<*, *>?, result: MethodChannel.Result, local: Boolean) {
        if (args == null) {
            result.error("ARGS", "Faltan argumentos", null)
            return
        }
        Thread {
            try {
                val response = if (local) {
                    val networks = wifiNetworks()
                    if (networks.isEmpty()) throw IOException("No hay una red Wi-Fi conectada")
                    performRequest(args, networks, allowDefault = false)
                } else {
                    val networks = internetNetworks()
                    if (networks.isEmpty()) throw IOException("Sin conexión a internet")
                    performRequest(args, networks, allowDefault = true)
                }
                runOnUiThread { result.success(response) }
            } catch (e: Exception) {
                runOnUiThread { result.error("NETWORK", e.message ?: "Error de red", null) }
            }
        }.start()
    }

    private fun performRequest(
        args: Map<*, *>,
        networks: List<Network>,
        allowDefault: Boolean,
    ): Map<String, Any?> {
        val method = (args["method"] as? String) ?: "GET"
        val url = args["url"] as? String ?: throw IllegalArgumentException("URL vacía")
        val timeout = (args["timeoutMs"] as? Int) ?: 20000
        val body = args["body"] as? String
        val headers = args["headers"] as? Map<*, *>
        val target = URL(url)

        // Si una red no llega al servidor (p. ej. los datos móviles no ven una
        // IP de la red local) se prueba con la siguiente y, al final, con la
        // conexión normal del sistema.
        val attempts: List<Network?> = networks.toMutableList<Network?>().also {
            if (allowDefault) it.add(null)
        }
        // Se guarda el error de CADA intento (antes solo se veía el último, que
        // podía ocultar el motivo real del primero).
        val errors = mutableListOf<String>()

        for (network in attempts) {
            val conn = (if (network != null) network.openConnection(target)
            else target.openConnection()) as HttpURLConnection
            try {
                conn.requestMethod = method
                conn.connectTimeout = minOf(timeout, 10000)
                conn.readTimeout = timeout
                conn.instanceFollowRedirects = false
                headers?.forEach { (k, v) ->
                    if (k is String && v is String) conn.setRequestProperty(k, v)
                }
                if (body != null) {
                    conn.doOutput = true
                    conn.outputStream.use { it.write(body.toByteArray(Charsets.UTF_8)) }
                }
                val status = conn.responseCode
                val stream = if (status >= 400) conn.errorStream else conn.inputStream
                val bytes = stream?.use { it.readBytes() } ?: ByteArray(0)
                if (bytes.size > MAX_BODY_BYTES) throw IOException("Respuesta demasiado grande")
                return mapOf(
                    "status" to status,
                    "body" to String(bytes, Charsets.UTF_8),
                    "retryAfter" to conn.getHeaderField("Retry-After"),
                )
            } catch (e: IOException) {
                errors.add("${networkLabel(network)}: ${e.javaClass.simpleName}: ${e.message}")
            } finally {
                conn.disconnect()
            }
        }
        val port = if (target.port == -1) target.defaultPort else target.port
        throw IOException(
            "no se pudo conectar a ${target.host}:$port " +
                "(${errors.joinToString("; ")})"
        )
    }

    // Nombre de la red para los mensajes de error.
    private fun networkLabel(network: Network?): String {
        if (network == null) return "conexión del sistema"
        val caps = connectivity().getNetworkCapabilities(network)
        return when {
            caps == null -> "red"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "Wi-Fi"
            caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "datos móviles"
            else -> "red"
        }
    }

    companion object {
        private const val MAX_BODY_BYTES = 1024 * 1024
    }
}
