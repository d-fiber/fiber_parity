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

import 'package:fiber_parity/src/engine/cycles/cycle_entry.dart';

/// Finds the loops of a walk over one value, a hash or a text: a value that
/// holds itself would be walked forever.
///
/// Below [trackFrom] levels of nesting it only counts the levels; deeper,
/// it keeps each value entered, and meeting one again means a loop, which
/// [isLooped] remembers until [takeLoop] reads it.
///
/// ```dart
/// final tracker = ValueTracker(trackFrom: 0);
/// tracker.enter(list); // CycleEntry.kept
/// tracker.enter(list); // CycleEntry.looped
/// ```
final class ValueTracker {
  /// The depth from which the values are kept.
  final int trackFrom;
  final List<Object> _values = <Object>[];
  int _depth = 0;
  bool _isLooped = false;

  /// A tracker that keeps the values from [trackFrom] levels deep.
  ValueTracker({this.trackFrom = 32});

  /// How many values are being walked.
  int get depth => _depth;

  /// Whether a loop was met since the last [takeLoop].
  bool get isLooped => _isLooped;

  /// Enters [value].
  @pragma('vm:prefer-inline')
  CycleEntry enter(Object value) {
    final depth = _depth;
    final isKept = depth >= trackFrom;
    if (isKept) {
      for (var index = _values.length - 1; index >= 0; index--) {
        if (!identical(_values[index], value)) continue;
        _isLooped = true;
        return CycleEntry.looped;
      }
      _values.add(value);
    }
    _depth = depth + 1;
    return isKept ? CycleEntry.kept : CycleEntry.entered;
  }

  /// Leaves a value that [enter] let in as [entry].
  @pragma('vm:prefer-inline')
  void leave(CycleEntry entry) {
    if (entry == CycleEntry.kept) _values.removeLast();
    _depth--;
  }

  /// Whether a loop was met, and forgets it for the next walk.
  bool takeLoop() {
    final isLooped = _isLooped;
    _isLooped = false;
    return isLooped;
  }
}
