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

part of '../../fiber_parity.dart';

const int _setSeed = 0x15b2d4e6;

/// A set: compared in any order, each element of one matching its own
/// element of the other.
///
/// While its elements compare with their own `==`, the other set is asked
/// `contains`. Once an element needs a deep search, such as a list, whose
/// own `==` is identity, every element looks for a free equal one, so
/// `{[1], [1]}` never equals `{[1], [2]}`. The hash code is a sum, so the
/// order of the elements never changes it.
final class SetShape extends ValueShape {
  const SetShape._();

  @override
  bool equals({required DeepComparer comparer, required Object a, required Object b}) {
    final left = a as Set<Object?>;
    final right = b as Set<Object?>;
    if (left.length != right.length) return false;
    final entry = comparer.tracker.enter(a: a, b: b);
    if (entry == CycleEntry.looped) return true;
    try {
      for (final element in left) {
        if (ValueShape.of(element).needsDeepSearch(element)) {
          return _matchAll(comparer: comparer, left: left.toList(), right: right.toList());
        }
        if (!right.contains(element)) return false;
      }
      return true;
    } finally {
      comparer.tracker.leave(entry);
    }
  }

  @override
  int hash({required DeepHasher hasher, required Object value}) {
    final entry = hasher.tracker.enter(value);
    if (entry == CycleEntry.looped) return loopHash;
    try {
      var sum = 0;
      for (final element in value as Set<Object?>) {
        sum = addHash(sum: sum, value: hasher.hashOf(element));
      }
      return finishHash(combineHash(hash: _setSeed, value: sum));
    } finally {
      hasher.tracker.leave(entry);
    }
  }

  @override
  int loopedHash(Object value) => combineHash(hash: _setSeed, value: (value as Set<Object?>).length);

  @override
  void render({required DeepRenderer renderer, required StringBuffer buffer, required Object value}) =>
      renderer.writeElements(buffer: buffer, values: value as Set<Object?>, open: '{', close: '}');

  @override
  bool needsDeepSearch(Object? value) => true;

  /// Whether each of [left] has its own equal in [right].
  static bool _matchAll({required DeepComparer comparer, required List<Object?> left, required List<Object?> right}) {
    final taken = List<bool>.filled(right.length, false);
    for (final element in left) {
      final index = _free(comparer: comparer, element: element, right: right, taken: taken);
      if (index < 0) return false;
      taken[index] = true;
    }
    return true;
  }

  static int _free({
    required DeepComparer comparer,
    required Object? element,
    required List<Object?> right,
    required List<bool> taken,
  }) {
    for (var index = 0; index < right.length; index++) {
      if (!taken[index] && comparer.equal(a: element, b: right[index])) {
        return index;
      }
    }
    return -1;
  }
}
