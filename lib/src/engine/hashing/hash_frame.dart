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

part of '../../fiber_parity.dart';

const int _sequenceSeed = 0x0d1c2b3a;
const int _setSeed = 0x15b2d4e6;
const int _mapSeed = 0x07e3f1a9;

/// A collection or a [Parity] whose hash code [DeepHasher] is building:
/// the hash codes of its [children] are mixed in one by one.
final class HashFrame {
  /// The value hashed.
  Object value = const Object();

  /// Its kind: [ValueKind.parity], [ValueKind.set], [ValueKind.map] or
  /// [ValueKind.sequence].
  ValueKind kind = ValueKind.sequence;

  /// The values whose hash codes make it: the fields, the elements, or the
  /// keys and values of a map one after the other.
  List<Object?> children = const <Object?>[];

  /// The next of [children] to hash.
  int index = 0;

  /// The hash code so far.
  int hash = 0;

  /// The hash code of the key whose value comes next, for a map.
  int key = 0;

  /// Whether [value] was added to the values on the path, to watch loops.
  bool isOnPath = false;

  /// Starts the frame of [value], of [kind], made of [children].
  void start({required Object value, required ValueKind kind, required List<Object?> children}) {
    this.value = value;
    this.kind = kind;
    this.children = children;
    index = 0;
    key = 0;
    isOnPath = false;
    hash = switch (kind) {
      ValueKind.parity => combineHash(hash: 0, value: value.runtimeType.hashCode),
      ValueKind.sequence => _sequenceSeed,
      _ => 0,
    };
  }

  /// Mixes the hash code of the child just read, [child].
  void add(int child) {
    switch (kind) {
      case ValueKind.set:
        hash = addHash(sum: hash, value: child);
      case ValueKind.map:
        if (index.isOdd) {
          key = child;
        } else {
          final pair = combineHash(
            hash: combineHash(hash: 0, value: key),
            value: child,
          );
          hash = addHash(sum: hash, value: finishHash(pair));
        }
      case ValueKind.parity || ValueKind.sequence || ValueKind.scalar:
        hash = combineHash(hash: hash, value: child);
    }
  }

  /// The hash code of [value].
  int finish() => switch (kind) {
    ValueKind.set => finishHash(combineHash(hash: _setSeed, value: hash)),
    ValueKind.map => finishHash(combineHash(hash: _mapSeed, value: hash)),
    _ => finishHash(hash),
  };

  /// Lets go of [value] and [children].
  void clear() {
    value = const Object();
    children = const <Object?>[];
  }
}
