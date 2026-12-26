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

import '../../support/models.dart';

void main() {
  test('a million comparisons and hash codes of a small value in time', () {
    // Arrange
    const a = ColoredPoint(x: 1, y: 2, color: 'red');
    const b = ColoredPoint(x: 1, y: 2, color: 'red');
    var equal = 0;
    var hash = 0;
    final stopwatch = Stopwatch()..start();

    // Act
    for (var step = 0; step < 1000000; step++) {
      if (a == b) equal++;
      hash ^= a.hashCode;
    }
    stopwatch.stop();

    // Assert
    expect(equal, 1000000);
    expect(hash, isNotNull);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 5)));
  });

  test('two sets of 10 000 values compare in time', () {
    // Arrange
    final a = Holder(<Point>{for (var index = 0; index < 10000; index++) Point(x: index, y: index)});
    final b = Holder(<Point>{for (var index = 9999; index >= 0; index--) Point(x: index, y: index)});
    final stopwatch = Stopwatch()..start();

    // Act
    final isEqual = a == b;
    stopwatch.stop();

    // Assert
    expect(isEqual, isTrue);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 2)));
  });

  test('a lazy iterable of 10 000 values compares in time', () {
    // Arrange
    final values = List<int>.generate(10000, (index) => index);
    final a = Holder(values.map((value) => value));
    final b = Holder(values.map((value) => value));
    final stopwatch = Stopwatch()..start();

    // Act
    final isEqual = a == b;
    stopwatch.stop();

    // Assert
    expect(isEqual, isTrue);
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
