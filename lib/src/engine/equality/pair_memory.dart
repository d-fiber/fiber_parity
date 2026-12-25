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

/// The pairs of values an equality has already met, so that a value that
/// holds itself, or a part shared by several branches, is compared once.
///
/// ```dart
/// final memory = PairMemory();
/// memory.add(a: left, b: right); // true: first time
/// memory.add(a: left, b: right); // false: already met
/// ```
library;

import 'dart:collection';

/// The pairs met by one equality, which a failed comparison inside it can
/// forget again.
final class PairMemory {
  final HashMap<Object, List<Object>> _pairs = HashMap<Object, List<Object>>.identity();
  final List<Object> _log = <Object>[];

  /// The pairs met so far, to [rollback] to.
  int get mark => _log.length;

  /// Adds the pair of [a] and [b], or returns false when it is already met.
  bool add({required Object a, required Object b}) {
    final met = _pairs[a];
    if (met == null) {
      _pairs[a] = <Object>[b];
    } else {
      for (final other in met) {
        if (identical(other, b)) return false;
      }
      met.add(b);
    }
    _log.add(a);
    return true;
  }

  /// Forgets the pairs added since [mark].
  void rollback(int mark) {
    while (_log.length > mark) {
      final a = _log.removeLast();
      final met = _pairs[a]!..removeLast();
      if (met.isEmpty) _pairs.remove(a);
    }
  }

  /// Forgets every pair.
  void clear() {
    _pairs.clear();
    _log.clear();
  }
}
