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

import 'package:fiber_parity/fiber_parity.dart';
import 'package:test/test.dart';

import '../../../support/models.dart';

void main() {
  const equality = DeepEquality();

  test('a map keyed by NaN compares the values at NaN', () {
    // Arrange
    final a = Holder(<Object?, Object?>{double.nan: 1});
    final b = Holder(<Object?, Object?>{double.nan: 2});

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isFalse);
    expect(a, Holder(<Object?, Object?>{double.nan: 1}));
  });

  test('DeepEquality compares the values at a NaN key deeply', () {
    // Arrange
    final a = <Object?, Object?>{
      double.nan: <int>[1],
    };
    final b = <Object?, Object?>{
      double.nan: <int>[2],
    };

    // Act
    final isEqual = equality.equals(a, b);

    // Assert
    expect(isEqual, isFalse);
    expect(
      equality.equals(a, <Object?, Object?>{
        double.nan: <int>[1],
      }),
      isTrue,
    );
  });

  test('the hash of a map keyed by NaN depends on its value', () {
    // Arrange
    final a = <Object?, Object?>{double.nan: 'first'};
    final b = <Object?, Object?>{double.nan: 'second'};

    // Act
    final isSameHash = equality.hash(a) == equality.hash(b);

    // Assert
    expect(isSameHash, isFalse);
  });

  test('toString shows the value at a NaN key', () {
    // Arrange
    final holder = Holder(<Object?, Object?>{double.nan: 'shown'});

    // Act
    final text = holder.toString();

    // Assert
    expect(text, "Holder(value: {NaN: 'shown'})");
  });
}
