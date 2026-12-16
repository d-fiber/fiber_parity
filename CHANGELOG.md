## 1.0.1

* Requires `collection` 1.19.1 and `meta` 1.19.0 or later, their latest versions.

## 1.0.0

* Adds `Parity`, a mixin that gives `==`, `hashCode` and `toString` to an immutable class from the fields it names in `props`, with `ParityProps`, `ParityIgnore` and `DeepEquality`. `const` constructors keep working.
* Compares lists, sets and maps by their contents at any depth, sets and maps in any order, with a hash code that agrees with `==`. A list never equals a set.
* Treats `double.nan` as equal to itself and `0.0` as equal to `-0.0` on every platform, so a value that holds a NaN stays found in a `Set`.
* Stops at a loop when a value holds itself through a list or a map, instead of overflowing the stack in `==`, `hashCode` and `toString`.
* Names each field in `toString`, as `Point(x: 1, y: 2)`, in debug and in release, with no global setting.
* Reads the fields straight from `props` in `==` and `hashCode`, so they allocate nothing once warm.
