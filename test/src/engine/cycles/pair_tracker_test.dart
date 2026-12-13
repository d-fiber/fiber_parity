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
import 'package:fiber_parity/src/engine/cycles/pair_tracker.dart';
import 'package:test/test.dart';

void main() {
  test('below the depth to track from, pairs are counted, not kept', () {
    // Arrange
    final tracker = PairTracker();
    final a = <int>[];
    final b = <int>[];

    // Act
    final first = tracker.enter(a: a, b: b);
    final second = tracker.enter(a: a, b: b);

    // Assert
    expect(first, CycleEntry.entered);
    expect(second, CycleEntry.entered);
    expect(tracker.depth, 2);
  });

  test('deep enough, a pair met again is a loop', () {
    // Arrange
    final tracker = _deep();
    final a = <int>[];
    final b = <int>[];

    // Act
    final first = tracker.enter(a: a, b: b);
    final second = tracker.enter(a: a, b: b);

    // Assert
    expect(first, CycleEntry.kept);
    expect(second, CycleEntry.looped);
  });

  test('the same values the other way round are another pair', () {
    // Arrange
    final tracker = _deep();
    final a = <int>[];
    final b = <int>[];

    // Act
    tracker.enter(a: a, b: b);
    final entry = tracker.enter(a: b, b: a);

    // Assert
    expect(entry, CycleEntry.kept);
  });

  test('after a loop, every pair is kept, even near the top', () {
    // Arrange
    final tracker = _deep();
    final a = <int>[];
    final b = <int>[];
    final kept = tracker.enter(a: a, b: b);
    tracker
      ..enter(a: a, b: b)
      ..leave(kept);
    for (var index = 1; index < PairTracker.trackFrom; index++) {
      tracker.leave(CycleEntry.entered);
    }

    // Act
    final entry = tracker.enter(a: <int>[], b: <int>[]);

    // Assert
    expect(tracker.depth, 2);
    expect(entry, CycleEntry.kept);
  });

  test('back at the top, the comparison after a loop counts again', () {
    // Arrange
    final tracker = _deep();
    final a = <int>[];
    final b = <int>[];
    final kept = tracker.enter(a: a, b: b);
    tracker
      ..enter(a: a, b: b)
      ..leave(kept);
    for (var index = 0; index < PairTracker.trackFrom; index++) {
      tracker.leave(CycleEntry.entered);
    }

    // Act
    final entry = tracker.enter(a: a, b: b);

    // Assert
    expect(tracker.depth, 1);
    expect(entry, CycleEntry.entered);
  });
}

/// A tracker already [PairTracker.trackFrom] comparisons deep.
PairTracker _deep() {
  final tracker = PairTracker();
  for (var index = 0; index < PairTracker.trackFrom; index++) {
    tracker.enter(a: index, b: index);
  }
  return tracker;
}
