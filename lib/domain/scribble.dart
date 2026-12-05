import 'dart:math';
import 'dart:ui';

import 'stroke.dart';

/// Riscar para apagar: un trazo que va y viene varias veces sobre la misma franja.
/// [pts] son ternas x, y, presión.
bool isScribble(List<double> pts) {
  final n = pts.length ~/ 3;
  if (n < 8) return false;
  var mx = 0.0, my = 0.0;
  for (var i = 0; i < n; i++) {
    mx += pts[i * 3];
    my += pts[i * 3 + 1];
  }
  mx /= n;
  my /= n;
  var xx = 0.0, yy = 0.0, xy = 0.0;
  for (var i = 0; i < n; i++) {
    final dx = pts[i * 3] - mx, dy = pts[i * 3 + 1] - my;
    xx += dx * dx;
    yy += dy * dy;
    xy += dx * dy;
  }
  // eje principal del trazo
  final a = .5 * atan2(2 * xy, xx - yy), c = cos(a), s = sin(a);
  final u = <double>[], v = <double>[];
  for (var i = 0; i < n; i++) {
    final dx = pts[i * 3] - mx, dy = pts[i * 3 + 1] - my;
    u.add(dx * c + dy * s);
    v.add(dy * c - dx * s);
  }
  final len = u.reduce(max) - u.reduce(min), wide = v.reduce(max) - v.reduce(min);
  if (len < 30 || wide > len * .6) return false; // muy corto, o redondo (círculo repasado)
  final swing = len * .35;
  var dir = 0, turns = 0;
  var ext = u.first;
  for (final x in u) {
    if (dir == 0) {
      if ((x - ext).abs() > swing) {
        dir = x > ext ? 1 : -1;
        ext = x;
      }
    } else if ((x - ext) * dir > 0) {
      ext = x;
    } else if ((ext - x) * dir > swing) {
      dir = -dir;
      ext = x;
      turns++;
    }
  }
  return turns >= 4;
}

/// Trazos tachados por [scribble]: los que toca y tienen al menos el 40 % de sus puntos dentro de su recuadro
/// (así una línea larga, como un eje o una tabla, no se borra por rozarla).
List<Stroke> scribbleHits(Iterable<Stroke> strokes, Stroke scribble, {String skip = ''}) {
  final q = scribble.pts, path = <Offset>[];
  var box = Rect.fromLTWH(q[0], q[1], 0, 0);
  for (var i = 0; i < q.length; i += 3) {
    final p = Offset(q[i], q[i + 1]);
    box = box.expandToInclude(Rect.fromLTWH(p.dx, p.dy, 0, 0));
    if (path.isNotEmpty) {
      final from = path.last, steps = (p - from).distance ~/ 3;
      for (var k = 1; k <= steps; k++) {
        path.add(Offset.lerp(from, p, k / (steps + 1))!);
      }
    }
    path.add(p);
  }
  final area = box.inflate(10);
  bool covered(Stroke t) {
    var inside = 0, total = 0;
    for (var i = 0; i < t.pts.length; i += 3) {
      total++;
      if (area.contains(Offset(t.pts[i], t.pts[i + 1]))) inside++;
    }
    return inside >= total * .4;
  }

  return [
    for (final t in strokes)
      if (t.k != skip && t.bounds.overlaps(area) && covered(t) && path.any((p) => t.hitBy(p, 2))) t
  ];
}
