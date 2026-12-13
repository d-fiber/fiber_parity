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

/// The hasher of the isolate, behind `hashCode` of [Parity] and
/// [DeepEquality.hash].
final DeepHasher _deepHasher = DeepHasher._();

/// Builds hash codes that agree with the [DeepComparer]: equal values,
/// collections included, get the same hash code.
///
/// A hash that meets a loop stops at once and, back at the top, falls back
/// to [ValueShape.loopedHash], which two equal values share whatever the
/// shape of their loops. The props of a [Parity] value go through a
/// `PropsSink` kept from one call to the next, so a hash allocates nothing
/// once warm.
final class DeepHasher {
  /// The loops of the hash under way.
  final ValueTracker tracker = ValueTracker();
  final List<PropsSink> _sinks = <PropsSink>[];

  DeepHasher._();

  /// The hash code of any [value], in agreement with the comparer.
  int hash(Object? value) {
    if (value == null) return 0;
    if (tracker.depth != 0) return hashOf(value);
    try {
      final hash = hashOf(value);
      return tracker.isLooped ? ValueShape.of(value).loopedHash(value) : hash;
    } finally {
      tracker.takeLoop();
    }
  }

  /// The hash code of [value], from its runtime type and its props.
  int hashParity(Parity value) {
    if (tracker.depth != 0) return _propsHash(value);
    try {
      final hash = _propsHash(value);
      return tracker.isLooped ? value.runtimeType.hashCode : hash;
    } finally {
      tracker.takeLoop();
    }
  }

  /// The hash code of [value] inside the hash of another value.
  int hashOf(Object? value) {
    if (value == null || tracker.isLooped) return 0;
    if (value is String || value is int || value is bool) return value.hashCode;
    if (value is Parity) return value.hashCode;
    final shape = ValueShape.of(value);
    return switch (shape) {
      ParityShape() => shape.hash(hasher: this, value: value),
      ScalarShape() => shape.hash(hasher: this, value: value),
      SequenceShape() => shape.hash(hasher: this, value: value),
      SetShape() => shape.hash(hasher: this, value: value),
      MapShape() => shape.hash(hasher: this, value: value),
    };
  }

  int _propsHash(Parity value) {
    final depth = tracker.depth;
    final entry = tracker.enter(value);
    if (entry == CycleEntry.looped) return loopHash;
    while (depth >= _sinks.length) {
      _sinks.add(PropsSink.hashing(this));
    }
    final sink = _sinks[depth]..startHash(value.runtimeType.hashCode);
    try {
      value.props(sink);
      return sink.hash;
    } finally {
      tracker.leave(entry);
    }
  }
}
