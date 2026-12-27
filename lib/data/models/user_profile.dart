/// Datos del usuario que devuelve el backend de login (POST /auth/login y
/// GET /auth/me).
class UserProfile {
  const UserProfile({
    required this.id,
    required this.nombres,
    required this.apellidos,
    required this.correo,
    required this.rol,
    required this.permisos,
    this.cedula,
    this.carrera,
    this.debeCambiarClave = false,
    this.correoVerificado = false,
  });

  final int id;
  final String nombres;
  final String apellidos;
  final String correo;

  /// ADMINISTRADOR, DOCENTE o ESTUDIANTE.
  final String rol;
  final List<String> permisos;
  final String? cedula;
  final String? carrera;

  /// true en el primer ingreso (contraseña temporal).
  final bool debeCambiarClave;
  final bool correoVerificado;

  String get displayName {
    final full = '$nombres $apellidos'.trim();
    return full.isEmpty ? correo : full;
  }

  bool has(String permiso) => permisos.contains(permiso);

  /// Docentes y administradores pueden modificar los rangos ambientales.
  bool get canConfigureRanges =>
      has('MONITOREO_CONFIGURAR') || rol == 'DOCENTE' || rol == 'ADMINISTRADOR';

  UserProfile copyWith({bool? debeCambiarClave, bool? correoVerificado}) =>
      UserProfile(
        id: id,
        nombres: nombres,
        apellidos: apellidos,
        correo: correo,
        rol: rol,
        permisos: permisos,
        cedula: cedula,
        carrera: carrera,
        debeCambiarClave: debeCambiarClave ?? this.debeCambiarClave,
        correoVerificado: correoVerificado ?? this.correoVerificado,
      );

  static String _s(Object? v) => v is String ? v : '';

  factory UserProfile.fromJson(Map<String, dynamic> j) {
    final carrera = j['carrera'];
    final permisos = j['permisos'];
    return UserProfile(
      id: j['id'] is int ? j['id'] as int : 0,
      nombres: _s(j['nombres']),
      apellidos: _s(j['apellidos']),
      correo: _s(j['correo']),
      rol: _s(j['rol']),
      permisos: permisos is List ? permisos.whereType<String>().toList() : const [],
      cedula: j['cedula'] is String ? j['cedula'] as String : null,
      carrera: carrera is Map<String, dynamic> && carrera['nombre'] is String
          ? carrera['nombre'] as String
          : (carrera is String ? carrera : null),
      debeCambiarClave: j['debe_cambiar_clave'] == true,
      correoVerificado: j['correo_verificado'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nombres': nombres,
        'apellidos': apellidos,
        'correo': correo,
        'rol': rol,
        'permisos': permisos,
        'cedula': cedula,
        'carrera': carrera,
        'debe_cambiar_clave': debeCambiarClave,
        'correo_verificado': correoVerificado,
      };
}
