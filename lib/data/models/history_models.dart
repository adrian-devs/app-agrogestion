/// Un punto del gráfico: el promedio de un tramo de tiempo.
class SeriesPoint {
  const SeriesPoint({
    required this.time,
    required this.value,
    required this.count,
  });

  final DateTime time;
  final double value;

  /// Cuántas mediciones se promediaron en este punto.
  final int count;
}

/// Resumen de una variable en el período consultado.
class HistoryStats {
  const HistoryStats({
    required this.average,
    required this.max,
    required this.maxAt,
    required this.min,
    required this.minAt,
    required this.count,
  });

  final double average;
  final double max;
  final DateTime maxAt;
  final double min;
  final DateTime minAt;
  final int count;
}

class HistorySeries {
  const HistorySeries({required this.points, required this.stats});

  static const empty = HistorySeries(points: [], stats: null);

  final List<SeriesPoint> points;

  /// null = no hay mediciones de esa variable en el período.
  final HistoryStats? stats;
}
