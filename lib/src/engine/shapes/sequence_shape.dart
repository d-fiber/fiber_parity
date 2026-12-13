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

const int _sequenceSeed = 0x0d1c2b3a;

/// A list, or any other iterable that is not a set: compared element by
/// element, in order.
///
/// Two lists are compared by index once their lengths agree; any other
/// iterable, such as the result of `where`, is walked once with its
/// iterator, never with `elementAt`. A list is written `[1, 2]`, another
/// iterable `(1, 2)`, as Dart writes them.
final class SequenceShape extends ValueShape {
  const SequenceShape._();

  @override
  bool equals({required DeepComparer comparer, required Object a, required Object b}) {
    final left = a as Iterable<Object?>;
    final right = b as Iterable<Object?>;
    final isListPair = left is List<Object?> && right is List<Object?>;
    if (isListPair && left.length != right.length) return false;
    final entry = comparer.tracker.enter(a: a, b: b);
    if (entry == CycleEntry.looped) return true;
    try {
      return isListPair
          ? _lists(comparer: comparer, a: left, b: right)
          : _iterables(comparer: comparer, a: left, b: right);
    } finally {
      comparer.tracker.leave(entry);
    }
  }

  @override
  int hash({required DeepHasher hasher, required Object value}) {
    final entry = hasher.tracker.enter(value);
    if (entry == CycleEntry.looped) return loopHash;
    try {
      var hash = _sequenceSeed;
      for (final element in value as Iterable<Object?>) {
        hash = combineHash(hash: hash, value: hasher.hashOf(element));
      }
      return finishHash(hash);
    } finally {
      hasher.tracker.leave(entry);
    }
  }

  @override
  int loopedHash(Object value) => combineHash(hash: _sequenceSeed, value: (value as Iterable<Object?>).length);

  @override
  void render({required DeepRenderer renderer, required StringBuffer buffer, required Object value}) {
    final isList = value is List<Object?>;
    renderer.writeElements(
      buffer: buffer,
      values: value as Iterable<Object?>,
      open: isList ? '[' : '(',
      close: isList ? ']' : ')',
    );
  }

  @override
  bool needsDeepSearch(Object? value) => true;

  static bool _lists({required DeepComparer comparer, required List<Object?> a, required List<Object?> b}) {
    for (var index = 0; index < a.length; index++) {
      if (!comparer.equal(a: a[index], b: b[index])) return false;
    }
    return true;
  }

  static bool _iterables({required DeepComparer comparer, required Iterable<Object?> a, required Iterable<Object?> b}) {
    final left = a.iterator;
    final right = b.iterator;
    while (true) {
      final isLeftRemaining = left.moveNext();
      if (isLeftRemaining != right.moveNext()) return false;
      if (!isLeftRemaining) return true;
      if (!comparer.equal(a: left.current, b: right.current)) return false;
    }
  }
}
