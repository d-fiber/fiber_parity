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

/// The comparer of the isolate, behind `==` of [Parity] and
/// [DeepEquality.equals].
final DeepComparer _deepComparer = DeepComparer._();

/// Compares two values by their contents, and two [Parity] values by their
/// props.
///
/// Texts, integers, booleans and [Parity] values, the most common fields,
/// are compared at once; any other value is compared by its [ValueShape]. The props of a
/// [Parity] value go through a `PropsSink` kept from one call to the next,
/// one per level of nesting, so a comparison allocates nothing once warm.
final class DeepComparer {
  /// The loops of the comparisons under way.
  final PairTracker tracker = PairTracker();
  final List<PropsSink> _sinks = <PropsSink>[];

  DeepComparer._();

  /// Whether [a] and [b] are equal: collections by their contents, NaN
  /// equal to NaN, [Parity] values by their `==`.
  bool equal({required Object? a, required Object? b}) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return false;
    if (a is String || a is int || a is bool) return a == b;
    if (a is Parity) return b is Parity && a == b;
    final shape = ValueShape.of(a);
    if (!identical(shape, ValueShape.of(b))) return false;
    return switch (shape) {
      ParityShape() => shape.equals(comparer: this, a: a, b: b),
      ScalarShape() => shape.equals(comparer: this, a: a, b: b),
      SequenceShape() => shape.equals(comparer: this, a: a, b: b),
      SetShape() => shape.equals(comparer: this, a: a, b: b),
      MapShape() => shape.equals(comparer: this, a: a, b: b),
    };
  }

  /// Whether [a] and [b], two [Parity] values that are not identical,
  /// have the same runtime type and the same props.
  bool parities({required Parity a, required Parity b}) {
    if (a.runtimeType != b.runtimeType) return false;
    final depth = tracker.depth;
    final entry = tracker.enter(a: a, b: b);
    if (entry == CycleEntry.looped) return true;
    while (depth >= _sinks.length) {
      _sinks.add(PropsSink.comparing(this));
    }
    final sink = _sinks[depth]..startCollect();
    try {
      b.props(sink);
      sink.startCompare();
      a.props(sink);
      return sink.isMatching;
    } finally {
      sink.clear();
      tracker.leave(entry);
    }
  }
}
