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

import 'package:test/test.dart';

import '../../../support/models.dart';

void main() {
  test('the text names each field', () {
    // Arrange
    const point = Point(x: 1, y: 2);

    // Act
    final text = point.toString();

    // Assert
    expect(text, 'Point(x: 1, y: 2)');
  });

  test('texts are quoted, so null and an empty text read apart', () {
    // Arrange
    const values = <Box<String>>[Box<String>(null), Box<String>(''), Box<String>('null')];

    // Act
    final texts = values.map((value) => value.toString()).toList();

    // Assert
    expect(texts, <String>['Box<String>(content: null)', "Box<String>(content: '')", "Box<String>(content: 'null')"]);
  });

  test('collections and nested values print their contents', () {
    // Arrange
    final holder = Holder(<Object?>[
      const Point(x: 1, y: 2),
      const <String>{'a'},
      const <String, int>{'b': 1},
      <int>[1].map((value) => value),
    ]);

    // Act
    final text = holder.toString();

    // Assert
    expect(text, "Holder(value: [Point(x: 1, y: 2), {'a'}, {'b': 1}, (1)])");
  });

  test('a value without fields prints its type', () {
    // Arrange
    const idle = Idle();

    // Act
    final text = idle.toString();

    // Assert
    expect(text, 'Idle()');
  });

  test('a subclass prints the fields of its superclass first', () {
    // Arrange
    const point = ColoredPoint(x: 1, y: 2, color: 'red');

    // Act
    final text = point.toString();

    // Assert
    expect(text, "ColoredPoint(x: 1, y: 2, color: 'red')");
  });

  test('a nested value keeps its own text', () {
    // Arrange
    const holder = Holder(Credentials(user: 'ada', password: 'secret'));

    // Act
    final text = holder.toString();

    // Assert
    expect(text, 'Holder(value: Credentials(user: ada))');
  });

  group('a text with quotes, backslashes or line breaks', () {
    test('quotes a text so that it cannot pass for another field', () {
      // Arrange
      const forged = Holder("a', other: 'b");

      // Act
      final text = forged.toString();

      // Assert
      expect(text, r"Holder(value: 'a\', other: \'b')");
    });

    test('writes a line break inside a text escaped, on one line', () {
      // Arrange
      const holder = Holder('first\nHolder(value: forged)');

      // Act
      final text = holder.toString();

      // Assert
      expect(text, r"Holder(value: 'first\nHolder(value: forged)')");
    });

    test('writes a backslash and a control character escaped', () {
      // Arrange
      const holder = Holder('a\\b\u001b[31m\t');

      // Act
      final text = holder.toString();

      // Assert
      expect(text, r"Holder(value: 'a\\b\x1B[31m\t')");
    });
  });
}
