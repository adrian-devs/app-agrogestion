// Flutter tiene su propia clase `Threshold` (curvas de animación): se oculta
// para usar la del proyecto.
import 'package:flutter/material.dart' hide Threshold;
import 'package:flutter/services.dart';

import '../../core/app_colors.dart';
import '../../data/models/environmental_variable.dart';
import '../../logic/alert_service.dart';
import '../../logic/range_input.dart';

class _Fields {
  final min = TextEditingController();
  final max = TextEditingController();
  void dispose() {
    min.dispose();
    max.dispose();
  }
}

/// Configuración de los rangos (mínimo y máximo) de cada variable.
///
/// - Los dos valores de cada variable son obligatorios: un campo vacío NUNCA
///   se convierte en 0.
/// - Solo se guarda si TODOS los campos son válidos (sin guardados a medias).
/// - Los rangos agronómicos los define el docente: no hay valores por defecto.
class ThresholdsTab extends StatefulWidget {
  const ThresholdsTab({super.key, required this.service, required this.canEdit});

  final AlertService service;

  /// false = solo consulta (estudiante).
  final bool canEdit;

  @override
  State<ThresholdsTab> createState() => _ThresholdsTabState();
}

class _ThresholdsTabState extends State<ThresholdsTab> {
  final _formKey = GlobalKey<FormState>();
  final Map<EnvVariable, _Fields> _fields = {
    for (final v in EnvVariable.values) v: _Fields(),
  };
  AutovalidateMode _mode = AutovalidateMode.onUserInteraction;
  bool _ready = false;
  bool _saving = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    widget.service.addListener(_onService);
    _load();
  }

  @override
  void dispose() {
    widget.service.removeListener(_onService);
    for (final f in _fields.values) {
      f.dispose();
    }
    super.dispose();
  }

  void _onService() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    await widget.service.refresh();
    if (!mounted) return;
    _fillFromService();
    setState(() => _ready = true);
  }

  void _fillFromService() {
    for (final v in EnvVariable.values) {
      final t = widget.service.thresholds[v];
      _fields[v]!.min.text = _fmt(t?.min);
      _fields[v]!.max.text = _fmt(t?.max);
    }
  }

  static String _fmt(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.round().toString() : v.toString();
  }

  Future<void> _save() async {
    // Sin doble guardado ni guardado sin permiso (el servicio lo vuelve a
    // comprobar: ocultar el botón no es la única protección).
    if (_saving || !widget.canEdit) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = AutovalidateMode.always; // desde ahora muestra todos los errores
      _formError = null;
    });

    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    final ranges = <EnvVariable, ({double? min, double? max})>{};
    for (final v in EnvVariable.values) {
      final r = validateRangeInput(v, _fields[v]!.min.text, _fields[v]!.max.text);
      if (!r.isValid) return; // no debería pasar: ya se validó el formulario
      ranges[v] = (min: r.min, max: r.max);
    }

    setState(() => _saving = true);
    final error = await widget.service.saveThresholds(ranges);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _formError = error;
    });
    if (error == null) {
      _fillFromService(); // muestra lo realmente guardado
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rangos guardados en el teléfono.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final hasDevice = service.deviceId != null;
    final enabled = widget.canEdit && hasDevice && !_saving;
    final anyConfigured = service.thresholds.values.any((t) => t.isConfigured);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Configuración de Umbrales',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.ink)),
        const SizedBox(height: 14),
        if (_ready && !hasDevice)
          const _Info(
              'Conéctate al ESP32 al menos una vez para poder configurar '
              'los rangos.')
        else if (_ready && !anyConfigured)
          const _Info('Aún no hay rangos definidos. Mientras no se configuren, '
              'no se generarán alertas.'),
        if (!widget.canEdit)
          const _Info('Solo el docente puede modificar los rangos. '
              'Aquí puedes consultarlos.'),
        Form(
          key: _formKey,
          autovalidateMode: _mode,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                _Section(
                  variable: EnvVariable.temperature,
                  icon: Icons.thermostat,
                  title: 'Temperatura (°C)',
                  fields: _fields[EnvVariable.temperature]!,
                  enabled: enabled,
                  onChanged: () => setState(() {}),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 18),
                  child: Divider(height: 1, color: AppColors.track),
                ),
                _Section(
                  variable: EnvVariable.humidity,
                  icon: Icons.water_drop_outlined,
                  title: 'Humedad Suelo (%)',
                  fields: _fields[EnvVariable.humidity]!,
                  enabled: enabled,
                  onChanged: () => setState(() {}),
                ),
                if (_formError != null) ...[
                  const SizedBox(height: 16),
                  _ErrorBox(_formError!),
                ],
                if (widget.canEdit) ...[
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: enabled ? _save : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Text('Guardar Configuración',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.variable,
    required this.icon,
    required this.title,
    required this.fields,
    required this.enabled,
    required this.onChanged,
  });

  final EnvVariable variable;
  final IconData icon;
  final String title;
  final _Fields fields;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.ink),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink)),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _RangeField(
                label: 'Mínimo',
                controller: fields.min,
                enabled: enabled,
                onChanged: onChanged,
                // El error de cada campo se muestra debajo de ese campo.
                validator: (_) =>
                    validateRangeInput(variable, fields.min.text, fields.max.text).minError,
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(12, 34, 12, 0),
              child: Text('-', style: TextStyle(color: AppColors.textLight)),
            ),
            Expanded(
              child: _RangeField(
                label: 'Máximo',
                controller: fields.max,
                enabled: enabled,
                onChanged: onChanged,
                validator: (_) =>
                    validateRangeInput(variable, fields.min.text, fields.max.text).maxError,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RangeField extends StatelessWidget {
  const _RangeField({
    required this.label,
    required this.controller,
    required this.enabled,
    required this.validator,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final String? Function(String?) validator;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted)),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          enabled: enabled,
          validator: validator,
          onChanged: (_) => onChanged(),
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true, signed: true),
          // Los filtros ayudan a escribir, pero NO sustituyen la validación.
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\-]')),
            LengthLimitingTextInputFormatter(11),
          ],
          style: const TextStyle(fontSize: 15, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: '--',
            isDense: true,
            filled: true,
            fillColor: const Color(0xFFEFF1F4),
            errorMaxLines: 3,
            errorStyle: const TextStyle(fontSize: 11, color: AppColors.red),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.red, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.red, width: 1.2),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, size: 18, color: AppColors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4D6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13, color: AppColors.ink)),
          ),
        ],
      ),
    );
  }
}
