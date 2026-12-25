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

/// The hash codes of [Parity] and [DeepEquality].
final DeepHasher _deepHasher = DeepHasher._();

/// Builds deep hash codes that agree with [DeepComparer], with a stack of
/// frames of its own rather than the call stack, so that a value nested
/// thousands of levels deep hashes without a stack overflow.
///
/// A value that holds itself gets the hash code of its kind and size, the
/// same for every loop of the same values: past [trackFrom] levels, the
/// values on the path are watched, and a value met again on its own path
/// marks the hash as looped and ends the walk.
final class DeepHasher {
  /// How deep the path goes before its values are watched for loops.
  static const int trackFrom = 32;

  final List<HashFrame> _frames = <HashFrame>[];
  final HashSet<Object> _path = HashSet<Object>.identity();
  int _top = 0;
  int _calls = 0;
  bool _isLooped = false;
  Object? _expected;
  bool _isDeferred = false;

  DeepHasher._();

  /// The deep hash code of [value].
  int hash(Object? value) {
    final leaf = _leafOf(value);
    if (leaf != null) return leaf;
    final root = value!;
    final base = _top;
    _calls++;
    try {
      final hash = _run(base: base, root: root);
      return _calls == 1 && _isLooped ? _loopedHashOf(root) : hash;
    } finally {
      while (_top > base) {
        _pop();
      }
      if (--_calls == 0) _isLooped = false;
    }
  }

  /// The `hashCode` of [Parity].
  ///
  /// When a hash code being built asks a field for its `hashCode`, it
  /// answers at once and lets the hasher read the fields on its own stack.
  int hashParity(Parity value) {
    if (identical(value, _expected)) {
      _expected = null;
      _isDeferred = true;
      return 0;
    }
    return hash(value);
  }

  int? _leafOf(Object? value) {
    if (value == null) return 0;
    if (value is String || value is int || value is bool) return value.hashCode;
    if (value is double) return value.isNaN ? nanHash : value.hashCode;
    return ValueKind.of(value) == ValueKind.scalar ? value.hashCode : null;
  }

  int _run({required int base, required Object root}) {
    _push(root);
    var result = 0;
    while (_top > base && !_isLooped) {
      final frame = _frames[_top - 1];
      if (frame.index < frame.children.length) {
        final child = frame.children[frame.index++];
        final leaf = _childHash(child);
        if (leaf != null) frame.add(leaf);
        continue;
      }
      final hash = frame.finish();
      _pop();
      if (_top > base) {
        _frames[_top - 1].add(hash);
      } else {
        result = hash;
      }
    }
    return result;
  }

  int? _childHash(Object? child) {
    final leaf = _leafOf(child);
    if (leaf != null) return leaf;
    final value = child!;
    if (value is Parity) {
      final own = _ownHash(value);
      if (own != null) return own;
    }
    if (_top >= trackFrom && _path.contains(value)) {
      _isLooped = true;
      return loopHash;
    }
    _push(value);
    return null;
  }

  int? _ownHash(Parity value) {
    final expected = _expected;
    _expected = value;
    _isDeferred = false;
    final int hash;
    final bool isDeferred;
    try {
      hash = value.hashCode;
    } finally {
      isDeferred = _isDeferred;
      _isDeferred = false;
      _expected = expected;
    }
    if (!isDeferred) return hash;
    return hash == 0 ? null : value.hashCode;
  }

  void _push(Object value) {
    if (_top == _frames.length) _frames.add(HashFrame());
    final frame = _frames[_top++];
    final kind = ValueKind.of(value);
    frame.start(
      value: value,
      kind: kind,
      children: switch (value) {
        final Parity parity => propsOf(parity),
        final List<Object?> list => list,
        final Map<Object?, Object?> map => <Object?>[
          for (final MapEntry(:key, :value) in map.entries) ...<Object?>[key, value],
        ],
        final Iterable<Object?> values => List<Object?>.of(values),
        _ => const <Object?>[],
      },
    );
    if (_top > trackFrom) frame.isOnPath = _path.add(value);
  }

  void _pop() {
    final frame = _frames[--_top];
    if (frame.isOnPath) _path.remove(frame.value);
    frame.clear();
  }

  static int _loopedHashOf(Object value) => switch (value) {
    Parity() => value.runtimeType.hashCode,
    Set<Object?>() => combineHash(hash: _setSeed, value: value.length),
    Map<Object?, Object?>() => combineHash(hash: _mapSeed, value: value.length),
    Iterable<Object?>() => combineHash(hash: _sequenceSeed, value: value.length),
    _ => loopHash,
  };
}
