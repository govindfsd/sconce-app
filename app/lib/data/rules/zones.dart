// Activity zones (contract 7.2): where movement counts. Same rule as the hub, checked against
// contract/fixtures/zone_cases.json.
import 'dart:math';

import '../models/models.dart';

const maxZones = 4;
const minZonePoints = 3;
const maxZonePoints = 12;

/// May movement centred at (x, y) alert? Never inside an ignore zone; with alert zones, only
/// inside one of them.
bool inActiveArea(List<Zone> zones, double x, double y) {
  var hasAlert = false, inAlert = false;
  for (final z in zones) {
    final inside = inPolygon(z.points, x, y);
    if (z.kind == 'ignore' && inside) return false;
    if (z.kind == 'alert') {
      hasAlert = true;
      inAlert = inAlert || inside;
    }
  }
  return !hasAlert || inAlert;
}

/// Even-odd ray test.
bool inPolygon(List<List<double>> p, double x, double y) {
  var inside = false;
  for (var i = 0, j = p.length - 1; i < p.length; j = i++) {
    final xi = p[i][0], yi = p[i][1], xj = p[j][0], yj = p[j][1];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
}

/// A new zone: a square in the middle of the picture.
Zone newZone(List<Zone> existing, String name) {
  var n = existing.length + 1;
  while (existing.any((z) => z.id == 'z$n')) {
    n++;
  }
  return Zone(id: 'z$n', name: name, kind: 'alert', points: const [[0.3, 0.3], [0.7, 0.3], [0.7, 0.7], [0.3, 0.7]]);
}

/// Adds a corner in the middle of the zone's longest side (so the shape does not change).
Zone addCorner(Zone z) {
  if (z.points.length >= maxZonePoints) return z;
  var best = 0;
  var bestLen = -1.0;
  for (var i = 0; i < z.points.length; i++) {
    final a = z.points[i], b = z.points[(i + 1) % z.points.length];
    final len = sqrt(pow(b[0] - a[0], 2) + pow(b[1] - a[1], 2));
    if (len > bestLen) {
      bestLen = len;
      best = i;
    }
  }
  final a = z.points[best], b = z.points[(best + 1) % z.points.length];
  final pts = [...z.points]..insert(best + 1, [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]);
  return z.copyWith(points: pts);
}

Zone removeCorner(Zone z, int i) =>
    z.points.length <= minZonePoints ? z : z.copyWith(points: [...z.points]..removeAt(i));

Zone moveCorner(Zone z, int i, double x, double y) {
  final pts = [...z.points];
  pts[i] = [x.clamp(0.0, 1.0), y.clamp(0.0, 1.0)];
  return z.copyWith(points: pts);
}
