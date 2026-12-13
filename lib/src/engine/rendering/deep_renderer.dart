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

/// The renderer of the isolate, behind `toString` of [Parity].
final DeepRenderer _deepRenderer = DeepRenderer._();

/// Writes a [Parity] value as `Task(id: '1', tags: ['home'])`: its type,
/// then each prop by name, texts quoted and collections by their contents.
///
/// A value met again inside itself is written `…`, as `Node(…)` or `[…]`.
/// The stack of the values being written is shared by the `toString` of
/// nested values, so a loop through several of them is found too.
final class DeepRenderer {
  /// The values being written.
  final ValueTracker tracker = ValueTracker(trackFrom: 0);

  DeepRenderer._();

  /// The text of [value].
  String describe(Parity value) {
    final buffer = StringBuffer()..write(value.runtimeType);
    final entry = tracker.enter(value);
    if (entry == CycleEntry.looped) return (buffer..write('(…)')).toString();
    try {
      buffer.write('(');
      value.props(PropsSink.writing(buffer));
      buffer.write(')');
    } finally {
      tracker.leave(entry);
    }
    return buffer.toString();
  }

  /// Writes [value] in [buffer].
  void write({required StringBuffer buffer, required Object? value}) {
    if (value == null) return buffer.write('null');
    ValueShape.of(value).render(renderer: this, buffer: buffer, value: value);
  }

  /// Writes [values] between [open] and [close], separated by commas.
  void writeElements({
    required StringBuffer buffer,
    required Iterable<Object?> values,
    required String open,
    required String close,
  }) {
    buffer.write(open);
    final entry = tracker.enter(values);
    if (entry == CycleEntry.looped) {
      buffer
        ..write('…')
        ..write(close);
      return;
    }
    try {
      var isFirst = true;
      for (final value in values) {
        if (!isFirst) buffer.write(', ');
        isFirst = false;
        write(buffer: buffer, value: value);
      }
      buffer.write(close);
    } finally {
      tracker.leave(entry);
    }
  }
}
