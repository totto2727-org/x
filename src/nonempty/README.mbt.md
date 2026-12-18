# totto2727/x/nonempty

Provides `NonEmpty[T]`, an immutable sequence guaranteed by construction to contain at least one element. See the [module README](../../README.mbt.md#setup) for consumer setup and package imports.

## Usage

Construct a non-empty sequence, transform it while preserving non-emptiness, and round-trip it through standard JSON.

```mbt check
///|
test {
  let items = @nonempty.NonEmpty("first", tail=["second", "third"][:])
  assert_eq(items.first(), "first")
  assert_eq(items.last(), "third")
  assert_eq(items.length(), 3)

  let encoded = items.to_json()
  let decoded : @nonempty.NonEmpty[String] = @json.from_json(encoded)
  assert_eq(decoded, items)
}
```

## Package behavior

- Stores `head : T` alongside `tail : ReadOnlyArray[T]` so an empty value cannot be constructed and the container cannot be mutated in place.
- Returns new `NonEmpty[T]` values from update operations such as `push`, `set`, `insert`, `append`, `concat`, `truncate`, `rev`, `dedup`, and `sort`, while `pop` returns `(NonEmpty[T], T)?` and `filter` returns `Array[T]`.
- Implements `ToJson` and `@json.FromJson` as standard JSON arrays, rejecting empty arrays and non-arrays on decoding.
- Implements `@copy.Copy`, `Eq`, `Compare`, `Hash`, `Debug`, `Show`, `iter`, and `iter2`.

## API

[Mooncakes API reference](https://mooncakes.io/docs/totto2727/x/nonempty)

_This README was generated from the [share-artifact skill](https://raw.githubusercontent.com/totto2727-org/agent/refs/heads/main/plugins/totto2727-coding/skills/share-artifact/SKILL.md) and [README template](https://raw.githubusercontent.com/totto2727-org/agent/refs/heads/main/plugins/totto2727-coding/skills/share-artifact/readme/template.md)._
