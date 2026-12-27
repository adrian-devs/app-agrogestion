import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../core/formatters.dart';
import '../../data/models/history_models.dart';

/// Gráfico de línea suave con área, dibujado a mano (sin paquetes).
/// Al tocar o arrastrar el dedo se muestra el valor y la hora del punto más
/// cercano.
class HistoryChart extends StatefulWidget {
  const HistoryChart({
    super.key,
    required this.points,
    required this.color,
    required this.unit,
    this.height = 220,
  });

  final List<SeriesPoint> points;
  final Color color;
  final String unit;
  final double height;

  @override
  State<HistoryChart> createState() => _HistoryChartState();
}

class _HistoryChartState extends State<HistoryChart> {
  int? _selected;

  @override
  void didUpdateWidget(HistoryChart old) {
    super.didUpdateWidget(old);
    if (!identical(old.points, widget.points)) _selected = null;
  }

  void _select(_Geometry geo, double dx) {
    final i = geo.nearest(dx);
    if (i != _selected) setState(() => _selected = i);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, widget.height);
          final geo = widget.points.isEmpty ? null : _Geometry(size, widget.points);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: geo == null ? null : (d) => _select(geo, d.localPosition.dx),
            onHorizontalDragStart:
                geo == null ? null : (d) => _select(geo, d.localPosition.dx),
            onHorizontalDragUpdate:
                geo == null ? null : (d) => _select(geo, d.localPosition.dx),
            child: CustomPaint(
              size: size,
              painter: _ChartPainter(
                geo: geo,
                color: widget.color,
                unit: widget.unit,
                selected: _selected,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Escalas y posiciones del gráfico (se usa para dibujar y para el toque).
class _Geometry {
  _Geometry(this.size, this.points) {
    var lo = points.first.value;
    var hi = points.first.value;
    for (final p in points) {
      lo = math.min(lo, p.value);
      hi = math.max(hi, p.value);
    }
    if (hi - lo < 1e-6) {
      lo -= 1;
      hi += 1;
    }
    step = _niceStep((hi - lo) / 4);
    yMin = (lo / step).floorToDouble() * step;
    yMax = (hi / step).ceilToDouble() * step;
    if (yMax - yMin < step) yMax = yMin + step;
    t0 = points.first.time.millisecondsSinceEpoch;
    t1 = points.last.time.millisecondsSinceEpoch;
  }

  static const left = 38.0;
  static const right = 12.0;
  static const top = 14.0;
  static const bottom = 26.0;

  final Size size;
  final List<SeriesPoint> points;
  late final double step;
  late final double yMin;
  late final double yMax;
  late final int t0;
  late final int t1;

  double get plotW => size.width - left - right;
  double get plotH => size.height - top - bottom;

  static double _niceStep(double raw) {
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final n = raw / mag;
    final nice = n <= 1 ? 1 : (n <= 2 ? 2 : (n <= 5 ? 5 : 10));
    return nice * mag;
  }

  double x(int i) {
    if (points.length == 1 || t1 == t0) return left + plotW / 2;
    final t = points[i].time.millisecondsSinceEpoch;
    return left + (t - t0) / (t1 - t0) * plotW;
  }

  double y(double v) => top + (1 - (v - yMin) / (yMax - yMin)) * plotH;

  int nearest(double dx) {
    var best = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < points.length; i++) {
      final d = (x(i) - dx).abs();
      if (d < bestDist) {
        bestDist = d;
        best = i;
      }
    }
    return best;
  }

  /// Hora en el eje: solo la hora si abarca menos de ~1,5 días.
  bool get shortSpan => (t1 - t0) <= const Duration(hours: 36).inMilliseconds;
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.geo,
    required this.color,
    required this.unit,
    required this.selected,
  });

  final _Geometry? geo;
  final Color color;
  final String unit;
  final int? selected;

  static const _gridColor = Color(0xFFE5E7EB);
  static const _labelStyle = TextStyle(fontSize: 10.5, color: AppColors.textMuted);

  @override
  void paint(Canvas canvas, Size size) {
    final g = geo;
    if (g == null) return;

    _drawGrid(canvas, g);
    _drawSeries(canvas, g);
    _drawXLabels(canvas, g);
    final s = selected;
    if (s != null && s < g.points.length) _drawSelection(canvas, g, s);
  }

  void _drawText(Canvas canvas, String text, Offset at,
      {TextStyle style = _labelStyle, Alignment align = Alignment.topLeft}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas,
        Offset(at.dx - tp.width * (align.x + 1) / 2, at.dy - tp.height * (align.y + 1) / 2));
  }

  void _drawGrid(Canvas canvas, _Geometry g) {
    final paint = Paint()
      ..color = _gridColor
      ..strokeWidth = 1;
    var v = g.yMin;
    while (v <= g.yMax + g.step / 2) {
      final yy = g.y(v);
      canvas.drawLine(Offset(_Geometry.left, yy),
          Offset(g.size.width - _Geometry.right, yy), paint);
      final label = g.step >= 1 ? v.round().toString() : v.toStringAsFixed(1);
      _drawText(canvas, label, Offset(_Geometry.left - 6, yy),
          align: Alignment.centerRight);
      v += g.step;
    }
  }

  Path _linePath(_Geometry g) {
    final pts = [for (var i = 0; i < g.points.length; i++) Offset(g.x(i), g.y(g.points[i].value))];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    if (pts.length == 1) return path;

    for (var i = 0; i < pts.length - 1; i++) {
      final p0 = i == 0 ? pts[i] : pts[i - 1];
      final p1 = pts[i];
      final p2 = pts[i + 1];
      final p3 = i + 2 < pts.length ? pts[i + 2] : p2;
      final lowY = math.min(p1.dy, p2.dy);
      final highY = math.max(p1.dy, p2.dy);
      // Curva suave sin salirse del tramo (evita "rebotes" falsos).
      final c1 = Offset(p1.dx + (p2.dx - p0.dx) / 6,
          (p1.dy + (p2.dy - p0.dy) / 6).clamp(lowY, highY).toDouble());
      final c2 = Offset(p2.dx - (p3.dx - p1.dx) / 6,
          (p2.dy - (p3.dy - p1.dy) / 6).clamp(lowY, highY).toDouble());
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  void _drawSeries(Canvas canvas, _Geometry g) {
    final baseY = _Geometry.top + g.plotH;
    final line = _linePath(g);

    if (g.points.length > 1) {
      final area = Path.from(line)
        ..lineTo(g.x(g.points.length - 1), baseY)
        ..lineTo(g.x(0), baseY)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.22), color.withValues(alpha: 0.02)],
          ).createShader(Rect.fromLTWH(0, _Geometry.top, g.size.width, g.plotH)),
      );
      canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
    }

    // Puntos visibles solo cuando son pocos (si no, ensucian el gráfico).
    if (g.points.length <= 40) {
      final dot = Paint()..color = AppColors.ink;
      for (var i = 0; i < g.points.length; i++) {
        canvas.drawCircle(Offset(g.x(i), g.y(g.points[i].value)), 3, dot);
      }
    }
  }

  void _drawXLabels(Canvas canvas, _Geometry g) {
    final n = g.points.length;
    final count = math.min(5, n);
    final y = g.size.height - _Geometry.bottom + 8;
    for (var k = 0; k < count; k++) {
      final i = count == 1 ? 0 : ((n - 1) * k / (count - 1)).round();
      final t = g.points[i].time;
      final text = g.shortSpan ? fmtTime(t) : '${two(t.day)}/${two(t.month)}';
      final align = k == 0 && count > 1
          ? Alignment.topLeft
          : (k == count - 1 && count > 1 ? Alignment.topRight : Alignment.topCenter);
      _drawText(canvas, text, Offset(g.x(i), y), align: align);
    }
  }

  void _drawSelection(Canvas canvas, _Geometry g, int i) {
    final p = g.points[i];
    final px = g.x(i);
    final py = g.y(p.value);

    canvas.drawLine(
      Offset(px, _Geometry.top),
      Offset(px, _Geometry.top + g.plotH),
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(Offset(px, py), 6, Paint()..color = Colors.white);
    canvas.drawCircle(
        Offset(px, py),
        6,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = color);

    final valueTp = TextPainter(
      text: TextSpan(
        text: '${fmtValue(p.value)} $unit',
        style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ink),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final timeTp = TextPainter(
      text: TextSpan(
        text: g.shortSpan ? fmtTime(p.time) : fmtShortDateTime(p.time),
        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final w = math.max(valueTp.width, timeTp.width) + 18;
    final h = valueTp.height + timeTp.height + 12;
    final bx = (px - w / 2).clamp(0.0, g.size.width - w).toDouble();
    var by = py - h - 12;
    if (by < 0) by = py + 12;

    final box = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, by, w, h), const Radius.circular(10));
    canvas.drawShadow(Path()..addRRect(box), Colors.black, 4, false);
    canvas.drawRRect(box, Paint()..color = Colors.white);
    valueTp.paint(canvas, Offset(bx + (w - valueTp.width) / 2, by + 6));
    timeTp.paint(
        canvas, Offset(bx + (w - timeTp.width) / 2, by + 6 + valueTp.height));
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      !identical(old.geo?.points, geo?.points) ||
      old.selected != selected ||
      old.color != color ||
      old.geo?.size != geo?.size;
}
