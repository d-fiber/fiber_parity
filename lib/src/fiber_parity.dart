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

import 'dart:collection';

import 'package:collection/collection.dart';
import 'package:fiber_parity/src/engine/equality/pair_memory.dart';
import 'package:fiber_parity/src/engine/hashing/hash_mixer.dart';
import 'package:fiber_parity/src/engine/numbers/number_rules.dart';
import 'package:fiber_parity/src/parity_ignore.dart';
import 'package:meta/meta.dart';

part 'deep_equality.dart';
part 'engine/equality/deep_comparer.dart';
part 'engine/hashing/deep_hasher.dart';
part 'engine/hashing/hash_frame.dart';
part 'engine/props/props_collector.dart';
part 'engine/rendering/deep_renderer.dart';
part 'engine/values/value_kind.dart';
part 'parity_props.dart';

/// A value compared by its fields rather than by its identity.
///
/// Two tasks read from the server at different times are two objects, yet
/// they are the same task when their fields are the same. Mix in [Parity]
/// and name the fields in [props]: `==`, [hashCode] and [toString] follow.
/// A `const` constructor keeps working.
///
/// ```dart
/// final class Task with Parity {
///   final String id;
///   final String title;
///   final List<String> tags;
///
///   const Task({required this.id, required this.title, this.tags = const []});
///
///   @override
///   void props(ParityProps props) => props
///     ..value(name: 'id', value: id)
///     ..value(name: 'title', value: title)
///     ..value(name: 'tags', value: tags);
/// }
///
/// final a = Task(id: '1', title: 'Pay', tags: ['home']);
/// final b = Task(id: '1', title: 'Pay', tags: ['home']);
/// a == b; // true: the lists are compared by their contents
/// {a, b}.length; // 1
/// a.toString(); // Task(id: '1', title: 'Pay', tags: ['home'])
/// ```
///
/// How the fields are compared:
///
/// - a list, or any other iterable that is not a set, compares element by
///   element, in order, at any depth, whatever its type: `[1, 2]` equals a
///   `Queue` of `1, 2` and `[1, 2].map((value) => value)`. A lazy iterable
///   runs again at each `==` and `hashCode`, so a field holds a [List];
/// - a set compares in any order, a map by its keys in any order and the
///   value of each key;
/// - a list never equals a set, nor a map;
/// - NaN equals NaN, and `0.0` equals `-0.0`, on every platform;
/// - another [Parity] value compares with its own `==`, anything else with
///   `==`.
///
/// Two values are equal only when they have the same runtime type: a
/// subclass is never equal to its superclass, so `==` stays symmetric. A
/// subclass that adds fields names them after those of its superclass:
///
/// ```dart
/// final class ColoredPoint extends Point {
///   final String color;
///
///   const ColoredPoint({
///     required super.x,
///     required super.y,
///     required this.color,
///   });
///
///   @override
///   void props(ParityProps props) {
///     super.props(props);
///     props.value(name: 'color', value: color);
///   }
/// }
/// ```
///
/// The class is immutable: its fields are `final`, and the analyzer warns
/// about one that is not. A list held in a field should not change once the
/// value is built either, or a set that holds the value no longer finds it:
/// give it `List.unmodifiable` when it comes from outside.
///
/// A value that holds itself, through a list for instance, compares, hashes
/// and prints without overflowing the stack, and so does a value nested
/// thousands of levels deep.
@immutable
mixin Parity {
  /// Names each field that makes this value what it is, with its value.
  ///
  /// `==`, [hashCode] and [toString] read the fields from here, in the order
  /// they are given. Give every field of the class, once, under its own
  /// name; the lint rules of Fiber report a field left out and a name that
  /// is not a field, and their quick fix writes the whole method:
  ///
  /// ```dart
  /// @override
  /// void props(ParityProps props) => props
  ///   ..value(name: 'id', value: id)
  ///   ..value(name: 'title', value: title);
  /// ```
  ///
  /// A field left out on purpose, such as a cache, carries [ParityIgnore].
  /// Only give fields to [props] while this method runs.
  void props(ParityProps props);

  /// Whether [other] has the same runtime type and the same fields.
  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Parity && _deepComparer.parities(a: this, b: other);

  /// A hash code built from the fields, which agrees with `==` for
  /// collections as well.
  @override
  int get hashCode => _deepHasher.hashParity(this);

  /// The type and each field by name, as `Task(id: '1', title: 'Pay')`.
  ///
  /// Texts are quoted, so `''` and `'null'` read apart from `null`, and
  /// their backslashes, quotes, line breaks and control characters are
  /// escaped, so a text stays on one line and never reads as another field:
  /// `Note(text: 'it\'s\nnew')`. Override it to hide a field, such as a
  /// password.
  @override
  String toString() => _deepRenderer.describe(this);
}
