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

import 'dart:collection';

import 'package:fiber_parity/fiber_parity.dart';
import 'package:test/test.dart';

import '../support/models.dart';

void main() {
  const equality = DeepEquality();

  test('compares collections outside of a parity', () {
    // Arrange
    final a = <String, List<int>>{
      'a': <int>[1, 2],
    };

    // Act
    final b = <String, List<int>>{
      'a': <int>[1, 2],
    };

    // Assert
    expect(equality.equals(a, b), isTrue);
    expect(equality.hash(a), equality.hash(b));
    expect(equality.equals(<int>[1], <int>{1}), isFalse);
  });

  test('keys a map by the contents of lists', () {
    // Arrange
    final names = LinkedHashMap<List<int>, String>(equals: equality.equals, hashCode: equality.hash);

    // Act
    names[<int>[1, 2]] = 'pair';

    // Assert
    expect(names[<int>[1, 2]], 'pair');
    expect(names[<int>[2, 1]], isNull);
  });

  test('compares paritys with their own equality', () {
    // Arrange
    const point = Point(x: 1, y: 2);

    // Act
    final isEqual = equality.equals(point, const Point(x: 1, y: 2));

    // Assert
    expect(isEqual, isTrue);
    expect(equality.hash(point), point.hashCode);
    expect(equality.isValidKey(null), isTrue);
  });

  test('is symmetric between a parity and another value', () {
    // Arrange
    const point = Point(x: 1, y: 2);

    // Act
    final values = <Object?>[
      1,
      null,
      <int>[1, 2],
      'a',
    ];

    // Assert
    for (final value in values) {
      expect(equality.equals(point, value), isFalse);
      expect(equality.equals(value, point), isFalse);
    }
  });
}
