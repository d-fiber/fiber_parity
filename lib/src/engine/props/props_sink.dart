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

/// The only [ParityProps]: receives the props of a [Parity] value for `==`,
/// `hashCode` and `toString`.
///
/// One class does the four jobs, switching on its [mode], so the
/// `props.value(name, value)` of every class always reaches the same
/// method, which the compiler inlines. Three subclasses, one per job, would
/// make that call site polymorphic and `==` about three times slower.
///
/// A comparison collects the props of the right-hand value, then compares
/// those of the left-hand one with them, in the same sink. The comparer and
/// the hasher keep their sinks from one call to the next, one per level of
/// nesting, so `==` and `hashCode` allocate nothing once warm.
final class PropsSink extends ParityProps {
  final DeepComparer? _comparer;
  final DeepHasher? _hasher;
  final StringBuffer? _buffer;
  final List<Object?> _values = <Object?>[];
  PropsSinkMode _mode;
  int _count = 0;
  int _index = 0;
  bool _isMatching = true;
  int _hash = 0;

  /// A sink that compares, for [comparer].
  PropsSink.comparing(DeepComparer comparer)
    : _comparer = comparer,
      _hasher = null,
      _buffer = null,
      _mode = PropsSinkMode.collect;

  /// A sink that hashes, for [hasher].
  PropsSink.hashing(DeepHasher hasher) : _comparer = null, _hasher = hasher, _buffer = null, _mode = PropsSinkMode.hash;

  /// A sink that writes in [buffer].
  PropsSink.writing(StringBuffer buffer)
    : _comparer = null,
      _hasher = null,
      _buffer = buffer,
      _mode = PropsSinkMode.write;

  /// What the sink does with the next props.
  PropsSinkMode get mode => _mode;

  /// Whether every prop compared matched, and both values gave as many.
  bool get isMatching => _isMatching && _index == _count;

  /// The hash code of the props given since [startHash].
  int get hash => finishHash(_hash);

  /// Starts to keep the props of the right-hand value of `==`.
  void startCollect() {
    _mode = PropsSinkMode.collect;
    _count = 0;
  }

  /// Starts to compare the props of the left-hand value with those kept.
  void startCompare() {
    _mode = PropsSinkMode.compare;
    _index = 0;
    _isMatching = true;
  }

  /// Starts a hash from [seed], the hash code of the runtime type.
  void startHash(int seed) {
    _mode = PropsSinkMode.hash;
    _hash = combineHash(hash: 0, value: seed);
  }

  /// Forgets the values kept, so that none is kept alive.
  void clear() {
    for (var index = 0; index < _count; index++) {
      _values[index] = null;
    }
    _count = 0;
  }

  @override
  @pragma('vm:prefer-inline')
  void value(String name, Object? value) {
    switch (_mode) {
      case PropsSinkMode.collect:
        _collect(value);
      case PropsSinkMode.compare:
        _compare(value);
      case PropsSinkMode.hash:
        _hash = combineHash(hash: _hash, value: _hasher!.hashOf(value));
      case PropsSinkMode.write:
        _write(name: name, value: value);
    }
  }

  @pragma('vm:prefer-inline')
  void _collect(Object? value) {
    if (_count < _values.length) {
      _values[_count] = value;
    } else {
      _values.add(value);
    }
    _count++;
  }

  @pragma('vm:prefer-inline')
  void _compare(Object? value) {
    final index = _index++;
    if (!_isMatching) return;
    if (index >= _count) {
      _isMatching = false;
      return;
    }
    final other = _values[index];
    if (identical(value, other)) return;
    _isMatching = _comparer!.equal(a: value, b: other);
  }

  void _write({required String name, required Object? value}) {
    final buffer = _buffer!;
    if (_index++ > 0) buffer.write(', ');
    buffer
      ..write(name)
      ..write(': ');
    _deepRenderer.write(buffer: buffer, value: value);
  }
}
