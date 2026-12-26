## 3.0.0

### Breaking changes

* `ParityProps.value` takes its two arguments by name, so a field reads `props.value(name: 'id', value: id)`. `dart fix --apply` rewrites the calls of a package; the table below lists the change.

  | Removed | Replacement |
  |---|---|
  | `props.value('id', id)` | `props.value(name: 'id', value: id)` |

* Requires Dart 3.13.0 or later.
* `toString` escapes the texts it quotes: a backslash is written `\\`, a single quote `\'`, a line feed `\n`, a carriage return `\r`, a tab `\t`, and any other control character as `\x1B`. A text such as `"a', other: 'b"` no longer reads as a second field, and a text with a line break stays on one line, so a log line cannot be forged through a field. Code or tests that compare the `toString` of a value holding such texts see the escaped form; texts without them print as before.

### Documentation

* The README and the `Parity` docs say that a list equals any other iterable of the same elements in order, such as a `Queue`, and that a lazy iterable runs again at each `==` and `hashCode`, so a field holds a `List`.

## 2.0.0

### Breaking changes

* A map keyed by NaN compares its values: `{double.nan: 1}` no longer equals `{double.nan: 2}`, its hash code depends on its values, and `toString` shows them instead of `null`. Nothing to change in code that relied on the documented behaviour; a test that expected `null` in `toString` now sees the value.
* A set or a map with an equality of its own, such as `Map.identity()`, a `SplayTreeSet` with a comparator or a `LinkedHashMap(equals: ...)`, is matched by the deep equality on both sides, never by its own `contains`: a case-insensitive set no longer equals a set that differs by case, and an identity map now equals a map of equal keys built apart. To keep a custom equality, wrap the collection in a `Parity` that overrides `==` and `hashCode`.
* An `int` equals a `double` only when the `double` holds exactly that `int`: on the VM, `9007199254740993` no longer equals `9007199254740992.0`. Convert the values to one type before they reach a parity if the rounding was intended.

### Fixes

* Compares, hashes and prints values nested a hundred thousand levels deep, lists, maps or chains of parities, without a `StackOverflowError`: the walks keep their own stack instead of the call stack.
* Keeps `hashCode` in agreement with `==` and `==` symmetric and transitive in the cases above.
* Nested parities still use their own `==`, `hashCode` and `toString` when they override them.

## 1.0.1

* Requires `collection` 1.19.1 and `meta` 1.19.0 or later, their latest versions.

## 1.0.0

* Adds `Parity`, a mixin that gives `==`, `hashCode` and `toString` to an immutable class from the fields it names in `props`, with `ParityProps`, `ParityIgnore` and `DeepEquality`. `const` constructors keep working.
* Compares lists, sets and maps by their contents at any depth, sets and maps in any order, with a hash code that agrees with `==`. A list never equals a set.
* Treats `double.nan` as equal to itself and `0.0` as equal to `-0.0` on every platform, so a value that holds a NaN stays found in a `Set`.
* Stops at a loop when a value holds itself through a list or a map, instead of overflowing the stack in `==`, `hashCode` and `toString`.
* Names each field in `toString`, as `Point(x: 1, y: 2)`, in debug and in release, with no global setting.
* Reads the fields straight from `props` in `==` and `hashCode`, so they allocate nothing once warm.
