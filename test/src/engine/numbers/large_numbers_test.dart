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

@TestOn('vm')
library;

import 'package:test/test.dart';

import '../../../support/models.dart';

void main() {
  test('an int equals a double only when the double holds it exactly', () {
    // Arrange
    final whole = Holder(int.parse('9007199254740993'));
    final decimal = Holder(double.parse('9007199254740992'));

    // Act
    final isEqual = whole == decimal;

    // Assert
    expect(isEqual, isFalse);
    expect(Holder(int.parse('9007199254740992')), decimal);
    expect(Holder(int.parse('9007199254740992')).hashCode, decimal.hashCode);
  });

  test('equality of numbers stays transitive past 2^53', () {
    // Arrange
    final a = Holder(int.parse('9007199254740993'));
    final b = Holder(double.parse('9007199254740992'));
    final c = Holder(int.parse('9007199254740992'));

    // Act
    final isTransitive = !(a == b && b == c) || a == c;

    // Assert
    expect(isTransitive, isTrue);
  });

  test('1 equals 1.0 and 0 equals -0.0, with the same hash codes', () {
    // Arrange
    const one = Holder(1);
    const zero = Holder(0);

    // Act
    final isOneEqual = one == const Holder(1.0);
    final isZeroEqual = zero == const Holder(-0.0);

    // Assert
    expect(isOneEqual, isTrue);
    expect(isZeroEqual, isTrue);
    expect(one.hashCode, const Holder(1.0).hashCode);
    expect(zero.hashCode, const Holder(-0.0).hashCode);
    expect(const Holder(1), isNot(const Holder(1.5)));
    expect(const Holder(1), isNot(const Holder(double.infinity)));
  });
}
