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

/// The equality of [Parity] and [DeepEquality].
final DeepComparer _deepComparer = DeepComparer._();

/// Compares two values deeply, with a stack of pairs of its own rather than
/// the call stack, so that a value nested thousands of levels deep compares
/// without a stack overflow.
///
/// Past [trackFrom] collections and parities, it remembers each pair it
/// meets and takes a pair met again as equal: a value that holds itself
/// stops at its loop, and a part shared by several branches is compared
/// once.
final class DeepComparer {
  /// How many collections and parities one comparison meets before it
  /// remembers the pairs.
  static const int trackFrom = 32;

  final List<Object?> _left = <Object?>[];
  final List<Object?> _right = <Object?>[];
  final PairMemory _memory = PairMemory();
  int _calls = 0;
  int _containers = 0;
  Object? _expectedA;
  Object? _expectedB;
  bool _isDeferred = false;

  DeepComparer._();

  /// Whether [a] and [b] are deeply equal.
  bool equal({required Object? a, required Object? b}) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    final base = _left.length;
    final mark = _memory.mark;
    _calls++;
    var isEqual = false;
    try {
      _left.add(a);
      _right.add(b);
      return isEqual = _run(base);
    } finally {
      _left.length = base;
      _right.length = base;
      if (!isEqual) _memory.rollback(mark);
      if (--_calls == 0) {
        _memory.clear();
        _containers = 0;
      }
    }
  }

  /// The `==` of [Parity]: [a] and [b] have the same runtime type and equal
  /// fields.
  ///
  /// When the comparison itself asks a field for its `==`, it answers at
  /// once and lets the comparison read the fields on its own stack.
  bool parities({required Parity a, required Parity b}) {
    if (identical(a, _expectedA) && identical(b, _expectedB)) {
      _expectedA = null;
      _expectedB = null;
      _isDeferred = true;
      return true;
    }
    return equal(a: a, b: b);
  }

  bool _run(int base) {
    while (_left.length > base) {
      final a = _left.removeLast();
      final b = _right.removeLast();
      if (!_step(a: a, b: b)) return false;
    }
    return true;
  }

  bool _step({required Object? a, required Object? b}) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    if (a is String || a is bool) return a == b;
    if (a is num) return b is num ? areNumbersEqual(a: a, b: b) : a == b;
    if (a is Parity) return b is Parity && _parity(a: a, b: b);
    final kind = ValueKind.of(a);
    if (kind != ValueKind.of(b)) return false;
    if (kind == ValueKind.scalar) return a == b;
    if (++_containers > trackFrom && !_memory.add(a: a, b: b)) return true;
    return switch (kind) {
      ValueKind.set => _sets(a: a as Set<Object?>, b: b as Set<Object?>),
      ValueKind.map => _maps(a: a as Map<Object?, Object?>, b: b as Map<Object?, Object?>),
      _ => _sequences(a: a as Iterable<Object?>, b: b as Iterable<Object?>),
    };
  }

  bool _parity({required Parity a, required Parity b}) {
    final expectedA = _expectedA;
    final expectedB = _expectedB;
    _expectedA = a;
    _expectedB = b;
    _isDeferred = false;
    final bool isEqual;
    final bool isDeferred;
    try {
      isEqual = a == b;
    } finally {
      isDeferred = _isDeferred;
      _isDeferred = false;
      _expectedA = expectedA;
      _expectedB = expectedB;
    }
    if (!isDeferred || !isEqual) return isEqual;
    if (a.runtimeType != b.runtimeType) return false;
    if (++_containers > trackFrom && !_memory.add(a: a, b: b)) return true;
    final left = propsOf(a);
    final right = propsOf(b);
    if (left.length != right.length) return false;
    _pushAll(a: left, b: right);
    return true;
  }

  bool _sequences({required Iterable<Object?> a, required Iterable<Object?> b}) {
    final left = a is List<Object?> ? a : List<Object?>.of(a);
    final right = b is List<Object?> ? b : List<Object?>.of(b);
    if (left.length != right.length) return false;
    _pushAll(a: left, b: right);
    return true;
  }

  void _pushAll({required List<Object?> a, required List<Object?> b}) {
    for (var index = a.length - 1; index >= 0; index--) {
      _left.add(a[index]);
      _right.add(b[index]);
    }
  }

  bool _sets({required Set<Object?> a, required Set<Object?> b}) {
    if (a.length != b.length) return false;
    final right = List<Object?>.of(b);
    final buckets = _bucketsOf(right);
    final taken = List<bool>.filled(right.length, false);
    for (final element in a) {
      final index = _free(element: element, right: right, taken: taken, bucket: buckets[_deepHasher.hash(element)]);
      if (index < 0) return false;
      taken[index] = true;
    }
    return true;
  }

  bool _maps({required Map<Object?, Object?> a, required Map<Object?, Object?> b}) {
    if (a.length != b.length) return false;
    final keys = <Object?>[];
    final values = <Object?>[];
    for (final MapEntry(:key, :value) in b.entries) {
      keys.add(key);
      values.add(value);
    }
    final buckets = _bucketsOf(keys);
    final taken = List<bool>.filled(keys.length, false);
    for (final MapEntry(:key, :value) in a.entries) {
      final bucket = buckets[_deepHasher.hash(key)];
      var found = -1;
      var isAmbiguous = false;
      for (final index in bucket ?? const <int>[]) {
        if (taken[index] || !equal(a: key, b: keys[index])) continue;
        if (found >= 0) {
          isAmbiguous = true;
          break;
        }
        found = index;
      }
      if (found < 0) return false;
      if (isAmbiguous) {
        found = -1;
        for (final index in bucket!) {
          if (!taken[index] && equal(a: key, b: keys[index]) && equal(a: value, b: values[index])) {
            found = index;
            break;
          }
        }
        if (found < 0) return false;
      } else {
        _left.add(value);
        _right.add(values[found]);
      }
      taken[found] = true;
    }
    return true;
  }

  int _free({
    required Object? element,
    required List<Object?> right,
    required List<bool> taken,
    required List<int>? bucket,
  }) {
    for (final index in bucket ?? const <int>[]) {
      if (!taken[index] && equal(a: element, b: right[index])) return index;
    }
    return -1;
  }

  static Map<int, List<int>> _bucketsOf(List<Object?> values) {
    final buckets = <int, List<int>>{};
    for (var index = 0; index < values.length; index++) {
      (buckets[_deepHasher.hash(values[index])] ??= <int>[]).add(index);
    }
    return buckets;
  }
}
