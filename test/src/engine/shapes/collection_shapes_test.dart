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

// Equal collections are built apart on purpose, through `apart`, so `==`
// cannot rely on identity: none of them is const.

import 'dart:collection';

import 'package:test/test.dart';

import '../../../support/models.dart';

void main() {
  test('lists compare by their elements, in order', () {
    // Arrange
    final a = apart(<int>[1, 2, 3]);

    // Act
    final b = apart(<int>[1, 2, 3]);

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(apart(<int>[3, 2, 1])));
    expect(a, isNot(apart(<int>[1, 2])));
  });

  test('nested lists compare at any depth', () {
    // Arrange
    final a = apart(<Object>[
      <int>[1],
      <Object>[
        <int>[2, 3],
      ],
    ]);

    // Act
    final b = apart(<Object>[
      <int>[1],
      <Object>[
        <int>[2, 3],
      ],
    ]);

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('sets compare in any order', () {
    // Arrange
    final a = apart(<int>{1, 2, 3});

    // Act
    final b = apart(<int>{3, 1, 2});

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(apart(<int>{1, 2, 4})));
  });

  test('sets of lists match each list once', () {
    // Arrange
    final a = apart(<List<int>>{
      <int>[1],
      <int>[1],
    });

    // Act
    final b = apart(<List<int>>{
      <int>[1],
      <int>[2],
    });

    // Assert
    expect(a, isNot(b));
    expect(
      a,
      apart(<List<int>>{
        <int>[1],
        <int>[1],
      }),
    );
  });

  test('sets whose elements share a hash code hash the same in any '
      'order', () {
    // Arrange
    final a = apart(<Colliding>{const Colliding(1), const Colliding(2)});

    // Act
    final b = apart(<Colliding>{const Colliding(2), const Colliding(1)});

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('maps compare by their keys in any order and their values', () {
    // Arrange
    final a = apart(<String, int>{'a': 1, 'b': 2});

    // Act
    final b = apart(<String, int>{'b': 2, 'a': 1});

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(apart(<String, int>{'a': 1, 'b': 3})));
    expect(a, isNot(apart(<String, int>{'a': 1, 'c': 2})));
  });

  test('a map value of null differs from a missing key', () {
    // Arrange
    final a = apart(<String, int?>{'a': null});

    // Act
    final b = apart(<String, int?>{'b': null});

    // Assert
    expect(a, isNot(b));
  });

  test('maps keyed by lists compare the keys by their contents', () {
    // Arrange
    final a = apart(<List<int>, String>{
      <int>[1]: 'one',
      <int>[2]: 'two',
    });

    // Act
    final b = apart(<List<int>, String>{
      <int>[2]: 'two',
      <int>[1]: 'one',
    });

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a,
      isNot(
        apart(<List<int>, String>{
          <int>[1]: 'one',
          <int>[2]: 'deux',
        }),
      ),
    );
  });

  test('a list equals any other iterable of the same elements in order', () {
    // Arrange
    final list = apart(<int>[1, 2]);

    // Act
    final queue = apart(Queue<int>.of(<int>[1, 2]));

    // Assert
    expect(<bool>[list == queue, queue == list, list.hashCode == queue.hashCode], <bool>[true, true, true]);
  });

  test('a list never equals a set or a map', () {
    // Arrange
    final list = apart(<int>[1, 2]);

    // Act
    final set = apart(<int>{1, 2});

    // Assert
    expect(list == set, isFalse);
    expect(set == list, isFalse);
    expect(apart(<int, int>{1: 2}) == list, isFalse);
  });

  test('a lazy iterable compares with a list of the same elements, and '
      'runs once per comparison', () {
    // Arrange
    var runs = 0;
    final lazy = <int>[1, 2, 3].map((value) {
      runs++;
      return value;
    });

    // Act
    final isEqual = apart(lazy) == apart(<int>[1, 2, 3]);

    // Assert
    expect(isEqual, isTrue);
    expect(runs, 3);
    expect(apart(lazy).hashCode, apart(<int>[1, 2, 3]).hashCode);
  });

  test('paritys inside collections compare by their fields', () {
    // Arrange
    final a = apart(<Point>{const Point(x: 1, y: 2)});

    // Act
    final b = apart(<Point>{const Point(x: 1, y: 2)});

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
  });

  test('a list of values inside a value compares each by its fields', () {
    // Arrange
    final a = apart(<Object?>[
      apart(<Point>[const Point(x: 1, y: 2), const Point(x: 3, y: 4)]),
    ]);

    // Act
    final b = apart(<Object?>[
      apart(<Point>[const Point(x: 1, y: 2), const Point(x: 3, y: 4)]),
    ]);

    // Assert
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      a,
      isNot(
        apart(<Object?>[
          apart(<Point>[const Point(x: 1, y: 2), const Point(x: 3, y: 5)]),
        ]),
      ),
    );
  });
}

/// A [Holder] of [value] built at run time, never a constant, so two equal
/// holders are never identical.
Holder apart(Object? value) => Holder(value);
