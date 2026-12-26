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

import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// A point, open to subclasses.
class Point with Parity {
  final int x;
  final int y;

  const Point({required this.x, required this.y});

  @override
  void props(ParityProps props) => props
    ..value(name: 'x', value: x)
    ..value(name: 'y', value: y);
}

/// A [Point] with one more field.
final class ColoredPoint extends Point {
  final String color;

  const ColoredPoint({required super.x, required super.y, required this.color});

  @override
  void props(ParityProps props) {
    super.props(props);
    props.value(name: 'color', value: color);
  }
}

/// A [Point] that adds no field.
final class Origin extends Point {
  const Origin() : super(x: 0, y: 0);
}

/// Holds any value, to compare collections, numbers and loops.
final class Holder with Parity {
  final Object? value;

  const Holder(this.value);

  @override
  void props(ParityProps props) => props.value(name: 'value', value: value);
}

/// A generic value with a nullable field.
final class Box<T> with Parity {
  final T? content;

  const Box(this.content);

  @override
  void props(ParityProps props) => props.value(name: 'content', value: content);
}

/// A plain class that a [Parity] value builds on.
abstract class Entity {
  const Entity();

  String get kind => 'entity';
}

/// [Parity] on a class that extends another one.
final class Tag extends Entity with Parity {
  final String name;

  const Tag(this.name);

  @override
  void props(ParityProps props) => props.value(name: 'name', value: name);
}

/// A sealed family of values.
sealed class Shape with Parity {
  const Shape();
}

/// A [Shape] with a radius.
final class Circle extends Shape {
  final double radius;

  const Circle(this.radius);

  @override
  void props(ParityProps props) => props.value(name: 'radius', value: radius);
}

/// A [Shape] with a side.
final class Square extends Shape {
  final double side;

  const Square(this.side);

  @override
  void props(ParityProps props) => props.value(name: 'side', value: side);
}

/// A value with no field.
base class Idle with Parity {
  const Idle();

  @override
  void props(ParityProps props) {}
}

/// A value that hides a field from its text.
final class Credentials with Parity {
  final String user;
  final String password;

  const Credentials({required this.user, required this.password});

  @override
  void props(ParityProps props) => props
    ..value(name: 'user', value: user)
    ..value(name: 'password', value: password);

  @override
  String toString() => 'Credentials(user: $user)';
}

/// A value with a field left out on purpose.
final class Search with Parity {
  final String query;
  @ParityIgnore()
  final int elapsed;

  const Search({required this.query, required this.elapsed});

  @override
  void props(ParityProps props) => props.value(name: 'query', value: query);
}

/// A value whose hash code is always the same, equal by its field: the
/// worst case of a hash set.
@immutable
final class Colliding {
  final int id;

  const Colliding(this.id);

  @override
  int get hashCode => 7;

  @override
  bool operator ==(Object other) => other is Colliding && other.id == id;
}
