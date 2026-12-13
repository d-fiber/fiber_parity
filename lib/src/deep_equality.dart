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

part of 'fiber_parity.dart';

/// The equality of [Parity], for any value: lists, sets and maps compare
/// by their contents.
///
/// Use it where a collection is compared or used as a key outside of a
/// [Parity] value, such as a map keyed by lists, or in the `==` of a class
/// that cannot mix in [Parity]:
///
/// ```dart
/// const equality = DeepEquality();
/// equality.equals(<int>[1, 2], <int>[1, 2]); // true
/// equality.equals(<int>{1, 2}, <int>{2, 1}); // true
///
/// final names = LinkedHashMap<List<String>, String>(
///   equals: equality.equals,
///   hashCode: equality.hash,
/// );
/// ```
///
/// It follows the rules that [Parity] documents: lists in order, sets
/// and maps in any order, NaN equal to NaN, and no stack overflow on a
/// value that holds itself.
final class DeepEquality implements Equality<Object?> {
  /// The deep equality.
  const DeepEquality();

  @override
  bool equals(Object? e1, Object? e2) => _deepComparer.equal(a: e1, b: e2);

  @override
  int hash(Object? e) => _deepHasher.hash(e);

  @override
  bool isValidKey(Object? o) => true;
}
