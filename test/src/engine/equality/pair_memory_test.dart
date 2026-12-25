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

import 'package:fiber_parity/src/engine/equality/pair_memory.dart';
import 'package:test/test.dart';

void main() {
  test('a pair is added once', () {
    // Arrange
    final memory = PairMemory();
    final a = <int>[];
    final b = <int>[];

    // Act
    final isFirstAdded = memory.add(a: a, b: b);
    final isSecondAdded = memory.add(a: a, b: b);

    // Assert
    expect(isFirstAdded, isTrue);
    expect(isSecondAdded, isFalse);
  });

  test('pairs are kept by identity, one value with several others', () {
    // Arrange
    final memory = PairMemory();
    final a = <int>[];
    final b = <int>[];
    final c = <int>[];

    // Act
    memory.add(a: a, b: b);
    final isOtherAdded = memory.add(a: a, b: c);
    final isEqualListAdded = memory.add(a: <int>[], b: b);

    // Assert
    expect(isOtherAdded, isTrue);
    expect(isEqualListAdded, isTrue);
  });

  test('a rollback forgets the pairs added after its mark', () {
    // Arrange
    final memory = PairMemory();
    final a = <int>[];
    final b = <int>[];
    final c = <int>[];
    memory.add(a: a, b: b);
    final mark = memory.mark;
    memory
      ..add(a: a, b: c)
      ..add(a: b, b: c);

    // Act
    memory.rollback(mark);

    // Assert
    expect(memory.add(a: a, b: b), isFalse);
    expect(memory.add(a: a, b: c), isTrue);
    expect(memory.add(a: b, b: c), isTrue);
  });

  test('clear forgets every pair', () {
    // Arrange
    final memory = PairMemory();
    final a = <int>[];
    final b = <int>[];
    memory.add(a: a, b: b);

    // Act
    memory.clear();

    // Assert
    expect(memory.add(a: a, b: b), isTrue);
    expect(memory.mark, 1);
  });
}
