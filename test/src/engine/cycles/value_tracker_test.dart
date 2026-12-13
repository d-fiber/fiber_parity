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
import 'package:test/test.dart';

void main() {
  test('below the depth to track from, values are counted, not kept', () {
    // Arrange
    final tracker = ValueTracker(trackFrom: 2);
    final value = <int>[];

    // Act
    final first = tracker.enter(value);
    final second = tracker.enter(value);

    // Assert
    expect(first, CycleEntry.entered);
    expect(second, CycleEntry.entered);
    expect(tracker.depth, 2);
    expect(tracker.isLooped, isFalse);
  });

  test('a value met again while it is walked is a loop', () {
    // Arrange
    final tracker = ValueTracker(trackFrom: 0);
    final value = <int>[];

    // Act
    final first = tracker.enter(value);
    final second = tracker.enter(value);

    // Assert
    expect(first, CycleEntry.kept);
    expect(second, CycleEntry.looped);
    expect(tracker.depth, 1);
    expect(tracker.isLooped, isTrue);
  });

  test('an equal value that is another object is no loop', () {
    // Arrange
    final tracker = ValueTracker(trackFrom: 0);

    // Act
    tracker.enter(<int>[1]);
    final entry = tracker.enter(<int>[1]);

    // Assert
    expect(entry, CycleEntry.kept);
    expect(tracker.isLooped, isFalse);
  });

  test('a value left can be entered again without a loop', () {
    // Arrange
    final tracker = ValueTracker(trackFrom: 0);
    final value = <int>[];

    // Act
    tracker.leave(tracker.enter(value));
    final entry = tracker.enter(value);

    // Assert
    expect(entry, CycleEntry.kept);
    expect(tracker.depth, 1);
  });

  test('takeLoop reads the loop and forgets it', () {
    // Arrange
    final tracker = ValueTracker(trackFrom: 0);
    final value = <int>[];
    tracker
      ..enter(value)
      ..enter(value);

    // Act
    final isFirst = tracker.takeLoop();
    final isSecond = tracker.takeLoop();

    // Assert
    expect(isFirst, isTrue);
    expect(isSecond, isFalse);
  });
}
