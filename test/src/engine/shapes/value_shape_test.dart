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
  test('a Parity value has the Parity shape', () {
    // Arrange
    const point = Point(x: 1, y: 2);

    // Act
    final shape = ValueShape.of(point);

    // Assert
    expect(shape, isA<ParityShape>());
  });

  test('sets, maps, lists and other iterables each have their shape', () {
    // Arrange
    final lazy = <int>[1, 2].where((value) => value > 0);

    // Act
    final shapes = <ValueShape>[
      ValueShape.of(<int>{1}),
      ValueShape.of(<int, int>{1: 1}),
      ValueShape.of(<int>[1]),
      ValueShape.of(lazy),
    ];

    // Assert
    expect(shapes[0], isA<SetShape>());
    expect(shapes[1], isA<MapShape>());
    expect(shapes[2], isA<SequenceShape>());
    expect(shapes[3], isA<SequenceShape>());
  });

  test('numbers, texts, null and other objects are scalars', () {
    // Arrange
    final values = <Object?>[1, 1.5, double.nan, 'a', true, null, Object()];

    // Act
    final shapes = values.map(ValueShape.of);

    // Assert
    expect(shapes, everyElement(isA<ScalarShape>()));
  });

  test('each shape is one constant object', () {
    // Arrange
    final first = ValueShape.of(<int>[1]);

    // Act
    final second = ValueShape.of(<String>['a']);

    // Assert
    expect(identical(first, second), isTrue);
  });

  test('only collections and NaN need a deep search in a set or a map', () {
    // Arrange
    final values = <Object?>[<int>[], <int>{}, <int, int>{}, double.nan];

    // Act
    final deep = values.where((value) => ValueShape.of(value).needsDeepSearch(value));
    final flat = <Object?>[
      1,
      'a',
      null,
      const Point(x: 1, y: 2),
    ].where((value) => ValueShape.of(value).needsDeepSearch(value));

    // Assert
    expect(deep, hasLength(4));
    expect(flat, isEmpty);
  });

  test('a looped hash keeps only the length, so equal loops agree', () {
    // Arrange
    final shape = ValueShape.of(<int>[]);

    // Act
    final short = shape.loopedHash(<int>[1, 2]);
    final long = shape.loopedHash(<int>[1, 2, 3]);

    // Assert
    expect(shape.loopedHash(<int>[3, 4]), short);
    expect(long, isNot(short));
  });
}
