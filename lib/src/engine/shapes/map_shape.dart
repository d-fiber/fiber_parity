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

const int _mapSeed = 0x07e3f1a9;

/// A map: compared by its keys, in any order, and the value of each key.
///
/// While its keys compare with their own `==`, the other map is asked
/// `containsKey`. Once a key needs a deep search, such as a list, every
/// entry looks for a free entry whose key and value are equal to its own.
/// The hash code is a sum over the entries, so their order never changes
/// it.
final class MapShape extends ValueShape {
  const MapShape._();

  @override
  bool equals({required DeepComparer comparer, required Object a, required Object b}) {
    final left = a as Map<Object?, Object?>;
    final right = b as Map<Object?, Object?>;
    if (left.length != right.length) return false;
    final entry = comparer.tracker.enter(a: a, b: b);
    if (entry == CycleEntry.looped) return true;
    try {
      for (final key in left.keys) {
        if (ValueShape.of(key).needsDeepSearch(key)) {
          return _matchEntries(comparer: comparer, a: left, b: right);
        }
        if (!right.containsKey(key)) return false;
        if (!comparer.equal(a: left[key], b: right[key])) return false;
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
      final map = value as Map<Object?, Object?>;
      var sum = 0;
      for (final key in map.keys) {
        final pair = combineHash(
          hash: combineHash(hash: 0, value: hasher.hashOf(key)),
          value: hasher.hashOf(map[key]),
        );
        sum = addHash(sum: sum, value: finishHash(pair));
      }
      return finishHash(combineHash(hash: _mapSeed, value: sum));
    } finally {
      hasher.tracker.leave(entry);
    }
  }

  @override
  int loopedHash(Object value) => combineHash(hash: _mapSeed, value: (value as Map<Object?, Object?>).length);

  @override
  void render({required DeepRenderer renderer, required StringBuffer buffer, required Object value}) {
    final entry = renderer.tracker.enter(value);
    if (entry == CycleEntry.looped) return buffer.write('{…}');
    try {
      final map = value as Map<Object?, Object?>;
      buffer.write('{');
      var isFirst = true;
      for (final key in map.keys) {
        if (!isFirst) buffer.write(', ');
        isFirst = false;
        renderer.write(buffer: buffer, value: key);
        buffer.write(': ');
        renderer.write(buffer: buffer, value: map[key]);
      }
      buffer.write('}');
    } finally {
      renderer.tracker.leave(entry);
    }
  }

  @override
  bool needsDeepSearch(Object? value) => true;

  /// Whether each entry of [a] has its own equal entry in [b].
  static bool _matchEntries({
    required DeepComparer comparer,
    required Map<Object?, Object?> a,
    required Map<Object?, Object?> b,
  }) {
    final right = b.keys.toList();
    final taken = List<bool>.filled(right.length, false);
    for (final key in a.keys) {
      var found = -1;
      for (var index = 0; index < right.length && found < 0; index++) {
        if (taken[index] || !comparer.equal(a: key, b: right[index])) continue;
        if (comparer.equal(a: a[key], b: b[right[index]])) found = index;
      }
      if (found < 0) return false;
      taken[found] = true;
    }
    return true;
  }
}
