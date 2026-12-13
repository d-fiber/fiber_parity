# fiber_parity

[![pub package](https://img.shields.io/pub/v/fiber_parity.svg)](https://pub.dev/packages/fiber_parity)
[![CI](https://github.com/d-fiber/fiber_parity/actions/workflows/ci.yml/badge.svg)](https://github.com/d-fiber/fiber_parity/actions/workflows/ci.yml)

Value equality for immutable Dart classes, without code generation.

A class mixes in `Parity` and names its fields in `props`. It then gets an `==` that compares those fields, deeply through lists, sets and maps, a `hashCode` that agrees with it, and a `toString` that names each field. It is pure Dart and works on every platform.

## Installation

```sh
dart pub add fiber_parity
```

## Usage

```dart
import 'package:fiber_parity/fiber_parity.dart';

final class Task with Parity {
  final String id;
  final List<String> tags;

  const Task({required this.id, this.tags = const []});

  @override
  void props(ParityProps props) => props
    ..value('id', id)
    ..value('tags', tags);
}
```

See [`example/bin/main.dart`](https://github.com/d-fiber/fiber_parity/blob/main/example/bin/main.dart) for every case in one program, and [CHANGELOG.md](https://github.com/d-fiber/fiber_parity/blob/main/CHANGELOG.md) for the changes.
