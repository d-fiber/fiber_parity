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

import 'dart:collection';

import 'package:test/test.dart';

import '../../../support/models.dart';

List<int> _list(int value) => <int>[value];

SplayTreeSet<String> _caseless(String text) =>
    SplayTreeSet<String>((a, b) => a.toLowerCase().compareTo(b.toLowerCase()))..add(text);

void main() {
  test('a map keyed by identity compares the same both ways', () {
    // Arrange
    final plain = Holder(<Object?, Object?>{const Point(x: 1, y: 2): 'a'});
    final identity = Holder(Map<Object?, Object?>.identity()..[Point(x: 1, y: int.parse('2'))] = 'a');

    // Act
    final isPlainEqual = plain == identity;
    final isIdentityEqual = identity == plain;

    // Assert
    expect(isPlainEqual, isTrue);
    expect(isIdentityEqual, isTrue);
    expect(plain.hashCode, identity.hashCode);
  });

  test('a set with its own comparator compares the same both ways', () {
    // Arrange
    const plain = Holder(<String>{'a'});
    final caseless = Holder(_caseless('A'));

    // Act
    final isPlainEqual = plain == caseless;
    final isCaselessEqual = caseless == plain;

    // Assert
    expect(isPlainEqual, isFalse);
    expect(isCaselessEqual, isFalse);
    expect(Holder(_caseless('a')), plain);
    expect(Holder(_caseless('a')).hashCode, plain.hashCode);
  });

  test('sets of equal lists match each element once', () {
    // Arrange
    final a = Holder(<Object?>{_list(1), _list(1)});
    final b = Holder(<Object?>{_list(1), _list(2)});

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isFalse);
  });

  test('a map with two equal keys matches each key with its value', () {
    // Arrange
    final a = Holder(<Object?, Object?>{_list(1): 'x', _list(1): 'y'});
    final b = Holder(<Object?, Object?>{_list(1): 'y', _list(1): 'x'});

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a, isNot(Holder(<Object?, Object?>{_list(1): 'x', _list(1): 'x'})));
  });

  test('a map or a set that holds more never equals', () {
    // Arrange
    const map = Holder(<String, int>{'a': 1});
    const set = Holder(<int>{1});

    // Act
    final isMapEqual = map == const Holder(<String, int>{'a': 1, 'b': 2});
    final isSetEqual = set == const Holder(<int>{1, 2});

    // Assert
    expect(isMapEqual, isFalse);
    expect(isSetEqual, isFalse);
  });

  test('iterables of different lengths are not equal', () {
    // Arrange
    final values = <int>[1, 2, 3];
    final a = Holder(values.map((value) => value));
    final b = Holder(values.take(2));

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isFalse);
  });
}
