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

import 'package:meta/meta.dart';
import 'package:test/test.dart';

import '../support/models.dart';

void main() {
  test('two values with the same fields are equal', () {
    // Arrange
    const a = Point(x: 1, y: 2);

    // Act
    const b = Point(x: 1, y: 2);

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('a value with one field that differs is not equal', () {
    // Arrange
    const a = Point(x: 1, y: 2);

    // Act
    const b = Point(x: 1, y: 3);

    // Assert
    expect(a, isNot(b));
  });

  test('a subclass is never equal to its superclass, either way', () {
    // Arrange
    const point = Point(x: 0, y: 0);

    // Act
    const origin = Origin();

    // Assert
    expect(point == origin, isFalse);
    expect(origin == point, isFalse);
    expect(origin, const Origin());
  });

  test('a subclass compares the fields it adds', () {
    // Arrange
    const red = ColoredPoint(x: 1, y: 2, color: 'red');

    // Act
    const blue = ColoredPoint(x: 1, y: 2, color: 'blue');

    // Assert
    expect(red, isNot(blue));
    expect(red, const ColoredPoint(x: 1, y: 2, color: 'red'));
  });

  test('two members of a sealed family with the same field differ', () {
    // Arrange
    const circle = Circle(2);

    // Act
    const square = Square(2);

    // Assert
    expect(circle == square, isFalse);
    expect(circle, const Circle(2));
  });

  test('the mixin gives the same equality on a class that extends another '
      'one', () {
    // Arrange
    const tag = Tag('home');

    // Act
    const same = Tag('home');

    // Assert
    expect(tag, same);
    expect(tag.kind, 'entity');
    expect(tag, isNot(const Tag('work')));
  });

  test('a nullable field compares null with null and with a value', () {
    // Arrange
    const empty = Box<int>(null);

    // Act
    const full = Box<int>(1);

    // Assert
    expect(empty, const Box<int>(null));
    expect(empty, isNot(full));
  });

  test('two generic values of different type arguments differ', () {
    // Arrange
    const ints = Box<int>(1);

    // Act
    const nums = Box<num>(1);

    // Assert
    expect(ints == nums, isFalse);
  });

  test('values without fields of the same type are equal', () {
    // Arrange
    const a = Idle();

    // Act
    const b = Idle();

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('a field left out of props does not change equality', () {
    // Arrange
    const first = Search(query: 'pay', elapsed: 10);

    // Act
    const second = Search(query: 'pay', elapsed: 99);

    // Assert
    expect(first, second);
  });

  test('a parity never equals a value of another kind', () {
    // Arrange
    const point = Point(x: 1, y: 2);

    // Act
    final others = <Object>[
      1,
      'Point(x: 1, y: 2)',
      <int>[1, 2],
    ];

    // Assert
    for (final other in others) {
      expect(point == other, isFalse);
    }
  });

  test('equal values find each other in a set and as map keys', () {
    // Arrange
    final set = <Point>{const Point(x: 1, y: 2)};

    // Act
    final map = <Point, String>{const Point(x: 1, y: 2): 'a'};

    // Assert
    expect(set.contains(const Point(x: 1, y: 2)), isTrue);
    expect(map[const Point(x: 1, y: 2)], 'a');
  });

  test('nested values compare by their fields', () {
    // Arrange
    const a = Holder(Holder(Point(x: 1, y: 2)));

    // Act
    const b = Holder(Holder(Point(x: 1, y: 2)));

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const Holder(Holder(Point(x: 1, y: 3)))));
  });

  test('props that throw leave the next comparison sound', () {
    // Arrange
    final throwing = Holder(_Throwing());

    // Act
    bool compare() => throwing == Holder(_Throwing());

    // Assert
    expect(compare, throwsStateError);
    expect(const Point(x: 1, y: 2), const Point(x: 1, y: 2));
    expect(const Point(x: 1, y: 2), isNot(const Point(x: 2, y: 1)));
  });
}

@immutable
final class _Throwing {
  @override
  int get hashCode => 0;

  @override
  bool operator ==(Object other) => throw StateError('no');
}
