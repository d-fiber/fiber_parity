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

/// The `toString` of [Parity].
final DeepRenderer _deepRenderer = DeepRenderer._();

/// What the renderer does with an item of its stack.
enum RenderStep {
  /// Writes a value.
  value,

  /// Writes a text as it is.
  text,

  /// Closes a collection or a [Parity], which leaves the path.
  leave,
}

/// Writes a [Parity] as `Task(id: '1', tags: ['home'])`, with a stack of its
/// own rather than the call stack, so that a value nested thousands of
/// levels deep prints without a stack overflow.
///
/// A collection or a [Parity] met again inside itself prints as `[…]`,
/// `{…}`, `(…)` or `Type(…)`.
final class DeepRenderer {
  final List<RenderStep> _steps = <RenderStep>[];
  final List<Object?> _items = <Object?>[];
  final HashSet<Object> _path = HashSet<Object>.identity();
  Object? _expected;
  bool _isDeferred = false;

  DeepRenderer._();

  /// The text of [value]: its type, then each field by name.
  ///
  /// When the renderer itself asks a field for its `toString`, it answers
  /// at once and writes the fields on its own stack.
  String describe(Parity value) {
    if (identical(value, _expected)) {
      _expected = null;
      _isDeferred = true;
      return '';
    }
    final buffer = StringBuffer();
    final base = _steps.length;
    try {
      _start(buffer: buffer, value: value);
      _run(buffer: buffer, base: base);
    } finally {
      while (_steps.length > base) {
        final step = _steps.removeLast();
        final item = _items.removeLast();
        if (step == RenderStep.leave) _path.remove(item);
      }
    }
    return buffer.toString();
  }

  void _run({required StringBuffer buffer, required int base}) {
    while (_steps.length > base) {
      final step = _steps.removeLast();
      final item = _items.removeLast();
      switch (step) {
        case RenderStep.text:
          buffer.write(item);
        case RenderStep.leave:
          _path.remove(item);
        case RenderStep.value:
          _write(buffer: buffer, value: item);
      }
    }
  }

  void _write({required StringBuffer buffer, required Object? value}) {
    if (value == null) return buffer.write('null');
    if (value is String) {
      buffer.write("'");
      for (final unit in value.codeUnits) {
        buffer.write(switch (unit) {
          0x5C => r'\\',
          0x27 => r"\'",
          0x0A => r'\n',
          0x0D => r'\r',
          0x09 => r'\t',
          < 0x20 || (>= 0x7F && <= 0x9F) => '\\x${unit.toRadixString(16).toUpperCase().padLeft(2, '0')}',
          _ => String.fromCharCode(unit),
        });
      }
      buffer.write("'");
      return;
    }
    final kind = ValueKind.of(value);
    if (kind == ValueKind.scalar) return buffer.write(value);
    if (value is Parity) {
      final own = _ownText(value);
      if (own != null) return buffer.write(own);
    }
    if (_path.contains(value)) {
      buffer.write(switch (value) {
        Parity() => '${value.runtimeType}(…)',
        Set<Object?>() || Map<Object?, Object?>() => '{…}',
        List<Object?>() => '[…]',
        _ => '(…)',
      });
      return;
    }
    _start(buffer: buffer, value: value);
  }

  String? _ownText(Parity value) {
    final expected = _expected;
    _expected = value;
    _isDeferred = false;
    final String text;
    final bool isDeferred;
    try {
      text = value.toString();
    } finally {
      isDeferred = _isDeferred;
      _isDeferred = false;
      _expected = expected;
    }
    if (!isDeferred) return text;
    return text.isEmpty ? null : value.toString();
  }

  void _start({required StringBuffer buffer, required Object value}) {
    _path.add(value);
    _push(step: RenderStep.leave, item: value);
    switch (value) {
      case final Parity parity:
        final names = <String>[];
        final values = <Object?>[];
        parity.props(PropsCollector(values: values, names: names));
        buffer
          ..write(parity.runtimeType)
          ..write('(');
        _push(step: RenderStep.text, item: ')');
        for (var index = values.length - 1; index >= 0; index--) {
          _push(step: RenderStep.value, item: values[index]);
          _push(step: RenderStep.text, item: '${names[index]}: ');
          if (index > 0) _push(step: RenderStep.text, item: ', ');
        }
      case final Map<Object?, Object?> map:
        buffer.write('{');
        _push(step: RenderStep.text, item: '}');
        final entries = map.entries.toList();
        for (var index = entries.length - 1; index >= 0; index--) {
          _push(step: RenderStep.value, item: entries[index].value);
          _push(step: RenderStep.text, item: ': ');
          _push(step: RenderStep.value, item: entries[index].key);
          if (index > 0) _push(step: RenderStep.text, item: ', ');
        }
      case final Iterable<Object?> values:
        final isSet = values is Set<Object?>;
        final isList = values is List<Object?>;
        buffer.write(isSet ? '{' : (isList ? '[' : '('));
        _push(step: RenderStep.text, item: isSet ? '}' : (isList ? ']' : ')'));
        final items = values.toList();
        for (var index = items.length - 1; index >= 0; index--) {
          _push(step: RenderStep.value, item: items[index]);
          if (index > 0) _push(step: RenderStep.text, item: ', ');
        }
    }
  }

  void _push({required RenderStep step, required Object? item}) {
    _steps.add(step);
    _items.add(item);
  }
}
