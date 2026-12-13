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
  test('a value that holds NaN equals itself and stays in a set', () {
    // Arrange
    const a = Holder(double.nan);

    // Act
    final set = <Holder>{a};

    // Assert
    expect(a, const Holder(double.nan));
    expect(a.hashCode, const Holder(double.nan).hashCode);
    expect(set.contains(const Holder(double.nan)), isTrue);
  });

  test('NaN inside a set or a list compares equal', () {
    // Arrange
    final a = Holder(<double>{double.nan, 1});

    // Act
    final b = Holder(<double>{1, double.nan});

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(Holder(List<double>.filled(1, double.nan)), Holder(List<double>.filled(1, double.nan)));
  });

  test('0.0 equals -0.0 with the same hash code', () {
    // Arrange
    const positive = Holder(0.0);

    // Act
    const negative = Holder(-0.0);

    // Assert
    expect(positive, negative);
    expect(positive.hashCode, negative.hashCode);
  });

  test('an int equals the double of the same value, as with ==', () {
    // Arrange
    const integer = Holder(1);

    // Act
    const decimal = Holder(1.0);

    // Assert
    expect(integer, decimal);
    expect(integer.hashCode, decimal.hashCode);
  });

  test('infinities compare by their sign', () {
    // Arrange
    const positive = Holder(double.infinity);

    // Act
    const negative = Holder(double.negativeInfinity);

    // Assert
    expect(positive, const Holder(double.infinity));
    expect(positive, isNot(negative));
  });
}
