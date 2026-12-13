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

/// The mixing of hash codes: the Jenkins one-at-a-time steps that
/// `Object.hash` uses too, kept to 29 bits so they stay small integers on
/// the web.
///
/// ```dart
/// var hash = combineHash(hash: 0, value: a.hashCode);
/// hash = combineHash(hash: hash, value: b.hashCode);
/// return finishHash(hash);
/// ```
library;

/// The hash code of a value met again inside itself.
const int loopHash = 0x1b873593;

const int _mask = 0x1fffffff;

/// Adds [value] to [sum], a hash code that does not depend on the order.
@pragma('vm:prefer-inline')
int addHash({required int sum, required int value}) => _mask & (sum + value);

/// Mixes [value] into [hash], in order.
@pragma('vm:prefer-inline')
int combineHash({required int hash, required int value}) {
  var result = _mask & (hash + value);
  result = _mask & (result + ((0x0007ffff & result) << 10));
  return result ^ (result >> 6);
}

/// Spreads the bits of a [hash] built with [combineHash].
@pragma('vm:prefer-inline')
int finishHash(int hash) {
  var result = _mask & (hash + ((0x03ffffff & hash) << 3));
  result = result ^ (result >> 11);
  return _mask & (result + ((0x00003fff & result) << 15));
}
