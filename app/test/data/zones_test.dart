import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sconce/data/models/models.dart';
import 'package:sconce/data/rules/zones.dart';

void main() {
  final file = jsonDecode(File('../contract/fixtures/zone_cases.json').readAsStringSync()) as Map<String, dynamic>;
  group('zones match contract/fixtures/zone_cases.json', () {
    for (final c in (file['cases'] as List).cast<Map<String, dynamic>>()) {
      test(c['name'] as String, () {
        final zones = (c['zones'] as List).map((z) => Zone.fromJson(z as Map<String, dynamic>)).toList();
        expect(inActiveArea(zones, (c['x'] as num).toDouble(), (c['y'] as num).toDouble()), c['expect']);
      });
    }
  });

  test('editing keeps the shape sensible', () {
    var z = newZone(const [], 'Zone 1');
    expect(z.points, hasLength(4));
    z = addCorner(z);
    expect(z.points, hasLength(5));
    expect(inActiveArea([z], 0.5, 0.5), isTrue, reason: 'adding a corner does not change the area');
    z = moveCorner(z, 0, -0.5, 2);
    expect(z.points[0], [0.0, 1.0], reason: 'kept inside the picture');
    z = removeCorner(removeCorner(removeCorner(z, 0), 0), 0);
    expect(z.points, hasLength(3), reason: 'never fewer than 3 corners');
    expect(newZone([z.copyWith(id: 'z2')], 'x').id, 'z3');
  });
}
