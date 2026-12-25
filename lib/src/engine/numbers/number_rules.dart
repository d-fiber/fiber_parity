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

/// The rules of numbers that `==` of Dart leaves to the platform.
///
/// `double.nan == double.nan` is false, and `identical` of two NaN is true
/// on the VM but false on the web. A value that holds a NaN must equal
/// itself on every platform, and be found again in a set, so NaN equals
/// NaN and every NaN has [nanHash]. `0.0 == -0.0` and their hash codes
/// already agree in Dart, so they need no rule.
///
/// On the VM, `==` of an `int` and a `double` rounds the `int`, so
/// `9007199254740993 == 9007199254740992.0` while their hash codes differ:
/// [areNumbersEqual] compares them exactly instead.
///
/// ```dart
/// areBothNaN(a: double.nan, b: double.nan); // true
/// areNumbersEqual(a: 1, b: 1.0); // true
/// ```
library;

/// The hash code of every NaN, whatever its bits.
const int nanHash = 0x0f3a9c51;

/// Whether [value] is a NaN.
@pragma('vm:prefer-inline')
bool isNaNValue(Object? value) => value is double && value.isNaN;

/// Whether [a] and [b] are both NaN, and so equal.
@pragma('vm:prefer-inline')
bool areBothNaN({required Object a, required Object b}) => a is double && b is double && a.isNaN && b.isNaN;

/// Whether [a] and [b] are the same number: NaN equals NaN, and an `int`
/// equals a `double` only when the `double` holds exactly that `int`.
bool areNumbersEqual({required num a, required num b}) {
  if (a is double && b is double) return a == b || (a.isNaN && b.isNaN);
  if (a is int && b is int) return a == b;
  final whole = a is int ? a : b as int;
  final decimal = a is double ? a : b as double;
  return decimal == decimal.truncateToDouble() && decimal.abs() < 9223372036854775808.0 && decimal.toInt() == whole;
}
