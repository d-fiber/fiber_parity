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
  test('a value that holds itself compares without overflow', () {
    // Arrange
    final first = <Object?>[];
    final a = Holder(first);
    first.add(a);
    final second = <Object?>[];
    final b = Holder(second);
    second.add(b);

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a, isNot(const Holder(<Object?>[1])));
  });

  test('two loops of different shapes but the same values share a hash '
      'code', () {
    // Arrange
    final short = <Object?>[];
    short.add(short);
    final long = <Object?>[];
    long.add(<Object?>[long]);

    // Act
    final isEqual = Holder(short) == Holder(long);

    // Assert
    expect(isEqual, isTrue);
    expect(Holder(short).hashCode, Holder(long).hashCode);
  });

  test('a map and a set that hold themselves hash and print', () {
    // Arrange
    final map = <String, Object?>{};
    map['self'] = map;
    final set = <Object?>{};
    set.add(<Object?>[set]);

    // Act
    final text = Holder(map).toString();

    // Assert
    expect(text, "Holder(value: {'self': {…}})");
    expect(Holder(map).hashCode, Holder(map).hashCode);
    expect(Holder(set).hashCode, Holder(set).hashCode);
    expect(Holder(set), Holder(set));
  });

  test('a value that holds itself prints the loop once', () {
    // Arrange
    final list = <Object?>[];
    final holder = Holder(list);
    list.add(holder);

    // Act
    final text = holder.toString();

    // Assert
    expect(text, 'Holder(value: [Holder(…)])');
  });

  test('loops of different values are not equal', () {
    // Arrange
    final first = <Object?>[1];
    first.add(first);
    final second = <Object?>[2];
    second.add(second);

    // Act
    final isEqual = Holder(first) == Holder(second);

    // Assert
    expect(isEqual, isFalse);
  });

  test('values nested deeper than any real value compare and hash', () {
    // Arrange
    Holder chain(int bottom) {
      var holder = Holder(bottom);
      for (var level = 0; level < 200; level++) {
        holder = Holder(<Object?>[holder]);
      }
      return holder;
    }

    // Act
    final a = chain(1);

    // Assert
    expect(a, chain(1));
    expect(a.hashCode, chain(1).hashCode);
    expect(a, isNot(chain(2)));
  });

  test('a loop that branches compares, hashes and prints in time', () {
    // Arrange
    final first = <Object?>[];
    first
      ..add(first)
      ..add(first)
      ..add(first);
    final second = <Object?>[];
    second
      ..add(second)
      ..add(second)
      ..add(second);
    final stopwatch = Stopwatch()..start();

    // Act
    final isEqual = Holder(first) == Holder(second);
    final isSameHash = Holder(first).hashCode == Holder(second).hashCode;
    final text = Holder(first).toString();
    stopwatch.stop();

    // Assert
    expect(isEqual, isTrue);
    expect(isSameHash, isTrue);
    expect(text, 'Holder(value: [[…], […], […]])');
    expect(stopwatch.elapsed, lessThan(const Duration(seconds: 1)));
  });
}
