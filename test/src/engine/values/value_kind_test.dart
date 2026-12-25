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

import 'package:fiber_parity/src/fiber_parity.dart';
import 'package:test/test.dart';

import '../../../support/models.dart';

void main() {
  test('a Parity value is of the parity kind', () {
    // Arrange
    const point = Point(x: 1, y: 2);

    // Act
    final kind = ValueKind.of(point);

    // Assert
    expect(kind, ValueKind.parity);
  });

  test('sets, maps, lists and other iterables each have their kind', () {
    // Arrange
    final lazy = <int>[1].map((value) => value);

    // Act
    final kinds = <ValueKind>[
      ValueKind.of(<int>{1}),
      ValueKind.of(<int, int>{1: 1}),
      ValueKind.of(<int>[1]),
      ValueKind.of(lazy),
    ];

    // Assert
    expect(kinds, <ValueKind>[ValueKind.set, ValueKind.map, ValueKind.sequence, ValueKind.sequence]);
  });

  test('numbers, texts, null and other objects are scalars', () {
    // Arrange
    final values = <Object?>[1, 1.5, double.nan, 'a', true, null, const Colliding(1)];

    // Act
    final kinds = values.map(ValueKind.of);

    // Assert
    expect(kinds, everyElement(ValueKind.scalar));
  });
}
