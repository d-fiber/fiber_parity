// Copyright (C) 2026 Fiber
//
// All rights reserved. This script, including its code and logic, is the
// exclusive property of Fiber. Redistribution, reproduction,
// or modification of any part of this script is strictly prohibited
// without prior written permission from Fiber.
//
// Conditions of use:
// - The code may not be copied, duplicated, or used, in whole or in part,
//   for any purpose without explicit authorization.
// - Redistribution of this code, with or without modification, is not
//   permitted unless expressly agreed upon by Fiber.
// - The name "Fiber" and any associated branding, logos, or
//   trademarks may not be used to endorse or promote derived products
//   or services without prior written approval.
//
// Disclaimer:
// THIS SCRIPT AND ITS CODE ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE, OR NON-INFRINGEMENT. IN NO EVENT SHALL
// Fiber BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
// EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING BUT NOT LIMITED TO LOSS OF USE,
// DATA, PROFITS, OR BUSINESS INTERRUPTION) ARISING OUT OF OR RELATED TO THE USE
// OR INABILITY TO USE THIS SCRIPT, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Unauthorized copying or reproduction of this script, in whole or in part,
// is a violation of applicable intellectual property laws and will result
// in legal action.

@Tags(<String>['fuzz'])
library;

import 'dart:collection';

import 'package:fiber_parity/fiber_parity.dart';
import 'package:test/test.dart';

import '../support/models.dart';

final class _Random {
  int _seed;

  _Random(this._seed);

  int next(int bound) {
    _seed = (_seed * 1103515245 + 12345) & 0x7fffffff;
    return _seed % bound;
  }
}

const List<Object?> _leaves = <Object?>[
  0,
  -0.0,
  0.0,
  1,
  1.0,
  double.nan,
  double.infinity,
  '',
  'a',
  'A',
  true,
  null,
  Point(x: 1, y: 1),
  Holder(double.nan),
];

Object? _build({required _Random random, required int depth}) {
  final leaf = _leaves[random.next(_leaves.length)];
  if (depth == 0) return leaf;
  return switch (random.next(7)) {
    0 => <Object?>[_build(random: random, depth: depth - 1), _build(random: random, depth: depth - 1)],
    1 => <Object?, Object?>{_build(random: random, depth: depth - 1): _build(random: random, depth: depth - 1)},
    2 => <Object?>{_build(random: random, depth: depth - 1)},
    3 => Holder(_build(random: random, depth: depth - 1)),
    4 => Map<Object?, Object?>.identity()..[_build(random: random, depth: depth - 1)] = leaf,
    5 => SplayTreeSet<String>((a, b) => a.toLowerCase().compareTo(b.toLowerCase()))..add('$leaf'),
    _ => leaf,
  };
}

void main() {
  const equality = DeepEquality();

  test('over 20 000 seeded pairs, equality is symmetric and agrees with the hash', () {
    // Arrange
    final random = _Random(162);
    final failures = <String>[];

    // Act
    for (var round = 0; round < 20000; round++) {
      final a = _build(random: random, depth: 3);
      final b = _build(random: random, depth: 3);
      final isEqual = equality.equals(a, b);
      if (isEqual != equality.equals(b, a)) failures.add('asymmetric: $a / $b');
      if (isEqual && equality.hash(a) != equality.hash(b)) failures.add('hash: $a / $b');
      if (!equality.equals(a, a)) failures.add('not reflexive: $a');
    }

    // Assert
    expect(failures, isEmpty);
  });
}
