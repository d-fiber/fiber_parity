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

import 'package:fiber_parity/src/engine/numbers/number_rules.dart';
import 'package:test/test.dart';

void main() {
  test('isNaNValue is true for NaN only', () {
    // Arrange
    const values = <Object?>[1.5, 0.0, -0.0, double.infinity, 1, 'NaN', null];

    // Act
    final found = values.where(isNaNValue);

    // Assert
    expect(isNaNValue(double.nan), isTrue);
    expect(isNaNValue(0.0 / 0.0), isTrue);
    expect(found, isEmpty);
  });

  test('two NaN are both NaN, whatever their bits', () {
    // Arrange
    const a = double.nan;

    // Act
    const b = 0.0 / 0.0;

    // Assert
    expect(areBothNaN(a: a, b: b), isTrue);
  });

  test('a NaN and a number are not both NaN', () {
    // Arrange
    const a = double.nan;

    // Act
    const b = 1.0;

    // Assert
    expect(areBothNaN(a: a, b: b), isFalse);
    expect(areBothNaN(a: b, b: a), isFalse);
    expect(areBothNaN(a: a, b: 'NaN'), isFalse);
  });

  test('0.0 and -0.0 need no rule: Dart already takes them as equal', () {
    // Arrange
    const a = 0.0;

    // Act
    const b = -0.0;

    // Assert
    expect(a == b, isTrue);
    expect(a.hashCode, b.hashCode);
    expect(areBothNaN(a: a, b: b), isFalse);
  });
}
