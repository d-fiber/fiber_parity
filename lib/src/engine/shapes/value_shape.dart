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

/// The kind of a value as the engine sees it, which says how it is
/// compared, hashed and written.
///
/// The family is closed: a value is a [ParityShape], a [SetShape], a
/// [MapShape], a [SequenceShape] or a [ScalarShape], picked once by
/// [ValueShape.of]. Two values of different shapes are never equal, which
/// is what keeps a list from equalling a set and `==` symmetric.
///
/// Each shape is one constant object. On the hot paths, `==` and
/// `hashCode`, the engine first takes texts, integers, booleans and
/// [Parity] values on a fast lane, with the same result their shape would
/// give, since they make most fields; it calls any other shape through an
/// exhaustive `switch`, so each call goes straight to a final class rather
/// than through a dispatch over five classes. The text, written far less
/// often, calls [render] directly.
sealed class ValueShape {
  /// A shape; each one has a single constant instance.
  const ValueShape();

  /// The shape of [value].
  @pragma('vm:prefer-inline')
  factory ValueShape.of(Object? value) {
    if (value is Parity) return const ParityShape._();
    if (value is Set<Object?>) return const SetShape._();
    if (value is Map<Object?, Object?>) return const MapShape._();
    if (value is Iterable<Object?>) return const SequenceShape._();
    return const ScalarShape._();
  }

  /// Whether [a] and [b], two values of this shape that are not
  /// identical, are equal.
  bool equals({required DeepComparer comparer, required Object a, required Object b});

  /// The hash code of [value], a value of this shape, inside another hash.
  int hash({required DeepHasher hasher, required Object value});

  /// The hash code of [value] once its hash met a loop: only what two
  /// equal values share whatever the shape of their loops, as their type
  /// and their length.
  int loopedHash(Object value);

  /// Writes [value] in [buffer], as `toString` shows it.
  void render({required DeepRenderer renderer, required StringBuffer buffer, required Object value});

  /// Whether `==` and `hashCode` of [value] tell apart values that the
  /// engine takes as equal, so a set or a map that holds it is searched
  /// one element at a time.
  bool needsDeepSearch(Object? value);
}
