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
import 'package:meta/meta.dart';
import 'package:test/test.dart';

import '../../support/models.dart';

/// A parity whose `==`, `hashCode` and `toString` decorate those of
/// [Parity].
@immutable
final class _Decorated with Parity {
  final int value;

  const _Decorated(this.value);

  @override
  void props(ParityProps props) => props.value(name: 'value', value: value);

  @override
  bool operator ==(Object other) => other is _Decorated && super == other;

  @override
  int get hashCode => super.hashCode + 1;

  @override
  String toString() => '<${super.toString()}>';
}

/// A parity that answers `==`, `hashCode` and `toString` on its own.
@immutable
final class _Own with Parity {
  final int value;

  const _Own(this.value);

  @override
  void props(ParityProps props) => props.value(name: 'value', value: value);

  @override
  bool operator ==(Object other) => other is _Own;

  @override
  int get hashCode => 7;

  @override
  String toString() => 'own';
}

void main() {
  test('a field that decorates the members of Parity is compared, hashed and written through them', () {
    // Arrange
    const a = Holder(_Decorated(1));
    const b = Holder(_Decorated(1));

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(const Holder(_Decorated(2))));
    expect(a.toString(), 'Holder(value: <_Decorated(value: 1)>)');
  });

  test('a field that answers the members of Parity on its own keeps its answers', () {
    // Arrange
    const a = Holder(_Own(1));
    const b = Holder(_Own(2));

    // Act
    final isEqual = a == b;

    // Assert
    expect(isEqual, isTrue);
    expect(a.hashCode, b.hashCode);
    expect(a.toString(), 'Holder(value: own)');
  });
}
