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

/// Value equality for immutable classes, without code generation.
///
/// A class mixes in `Parity` and names its fields in `props`. It then gets
/// an `==` that compares those fields, deeply through lists, sets and maps,
/// a `hashCode` that agrees with it, and a `toString` that names each
/// field:
///
/// ```dart
/// final class Point with Parity {
///   final int x;
///   final int y;
///
///   const Point({required this.x, required this.y});
///
///   @override
///   void props(ParityProps props) => props
///     ..value(name: 'x', value: x)
///     ..value(name: 'y', value: y);
/// }
///
/// const Point(x: 1, y: 2) == const Point(x: 1, y: 2); // true
/// const Point(x: 1, y: 2).toString(); // Point(x: 1, y: 2)
/// ```
library;

export 'package:fiber_parity/src/fiber_parity.dart' show DeepEquality, Parity, ParityProps;
export 'package:fiber_parity/src/parity_ignore.dart';
