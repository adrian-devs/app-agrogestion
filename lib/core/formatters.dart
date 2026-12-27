/// Formatos de fecha y número usados por el historial.
String two(int n) => n.toString().padLeft(2, '0');

/// 25/10/2026
String fmtDate(DateTime d) => '${two(d.day)}/${two(d.month)}/${d.year}';

/// 14:30
String fmtTime(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

/// 14:30:05
String fmtTimeSeconds(DateTime d) =>
    '${two(d.hour)}:${two(d.minute)}:${two(d.second)}';

/// 25/10 14:30
String fmtShortDateTime(DateTime d) =>
    '${two(d.day)}/${two(d.month)} ${fmtTime(d)}';

/// 28.5
String fmtValue(double v) => v.toStringAsFixed(1);
