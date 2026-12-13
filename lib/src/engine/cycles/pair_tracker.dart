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
import 'package:fiber_parity/src/engine/cycles/value_tracker.dart';

/// Finds the loops of a comparison: two values that hold themselves would
/// be compared forever.
///
/// Below [trackFrom] levels of nesting, which real values seldom reach, it
/// only counts the levels, so a plain value pays nothing for it. Deeper, it
/// keeps each pair entered, and meeting one again means a loop: the
/// comparison takes the pair as equal as far as the loop goes. From then on
/// every pair is kept, so the rest of the loop is cut short too, until the
/// comparison is back at the top.
final class PairTracker {
  /// The depth from which the pairs are kept.
  ///
  /// It is a constant, unlike [ValueTracker.trackFrom], because the
  /// comparer checks it on every `==`: a constant folds into the check,
  /// and a field read there made `==` about 5% slower.
  static const int trackFrom = 32;
  final List<Object> _left = <Object>[];
  final List<Object> _right = <Object>[];
  int _depth = 0;
  bool _isLooped = false;

  /// A tracker with no comparison open.
  PairTracker();

  /// How many comparisons are open.
  int get depth => _depth;

  /// Enters the comparison of [a] with [b].
  @pragma('vm:prefer-inline')
  CycleEntry enter({required Object a, required Object b}) {
    final depth = _depth;
    if (depth < trackFrom && !_isLooped) {
      _depth = depth + 1;
      return CycleEntry.entered;
    }
    for (var index = _left.length - 1; index >= 0; index--) {
      if (identical(_left[index], a) && identical(_right[index], b)) {
        _isLooped = true;
        return CycleEntry.looped;
      }
    }
    _depth = depth + 1;
    _left.add(a);
    _right.add(b);
    return CycleEntry.kept;
  }

  /// Leaves a comparison that [enter] let in as [entry].
  @pragma('vm:prefer-inline')
  void leave(CycleEntry entry) {
    if (entry == CycleEntry.kept) {
      _left.removeLast();
      _right.removeLast();
    }
    if (--_depth == 0) _isLooped = false;
  }
}
