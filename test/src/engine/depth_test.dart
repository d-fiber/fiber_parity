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

List<Object?> _nestedLists(int depth) {
  var list = <Object?>[0];
  for (var level = 0; level < depth; level++) {
    list = <Object?>[list];
  }
  return list;
}

Holder _chain(int depth) {
  var holder = const Holder(0);
  for (var level = 0; level < depth; level++) {
    holder = Holder(holder);
  }
  return holder;
}

Map<String, Object?> _nestedMaps(int depth) {
  var map = <String, Object?>{'leaf': 0};
  for (var level = 0; level < depth; level++) {
    map = <String, Object?>{'child': map};
  }
  return map;
}

void main() {
  test('lists nested 100 000 deep compare, hash and print', () {
    // Arrange
    final a = Holder(_nestedLists(100000));
    final b = Holder(_nestedLists(100000));

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a.hashCode, b.hashCode);
    expect(a.toString().startsWith('Holder(value: [[[['), isTrue);
  });

  test('a chain of 100 000 parities compares, hashes and prints', () {
    // Arrange
    final a = _chain(100000);
    final b = _chain(100000);

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a.hashCode, b.hashCode);
    expect(a.toString().endsWith('Holder(value: 0)${')' * 100000}'), isTrue);
  });

  test('maps nested 100 000 deep through their values compare and hash', () {
    // Arrange
    final a = Holder(_nestedMaps(100000));
    final b = Holder(_nestedMaps(100000));

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a.hashCode, b.hashCode);
  });

  test('a difference at the bottom of a deep value is found', () {
    // Arrange
    final a = Holder(_nestedLists(50000));
    final b = Holder(<Object?>[_nestedLists(49999)..add(1)]);

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isFalse);
    expect(_chain(50000), isNot(_chain(50001)));
  });
}
