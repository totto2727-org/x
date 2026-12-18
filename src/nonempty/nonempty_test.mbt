///|
test "NonEmpty::singleton - creates a one-element sequence" {
  let single = @nonempty.NonEmpty::singleton(10)
  inspect(single.length(), content="1")
  inspect(single.first(), content="10")
  inspect(single.last(), content="10")
  debug_inspect(single.to_array(), content="[10]")
  debug_inspect(
    single.to_readonly_array(),
    content=(
      #|<ReadOnlyArray: [10]>
    ),
  )
}

///|
test "NonEmpty::NonEmpty - copies tail view to prevent aliasing" {
  let source = [2, 3]
  let values = @nonempty.NonEmpty(1, tail=source[:])
  source[0] = 99
  debug_inspect(values.to_array(), content="[1, 2, 3]")
  assert_eq(values, @nonempty.NonEmpty::{ head: 1, tail: [2, 3], })
}

///|
test "NonEmpty::from_array - returns None for an empty view" {
  let empty : Array[Int32] = []
  debug_inspect(@nonempty.NonEmpty::from_array(empty[:]), content="None")
}

///|
test "NonEmpty::from_array - separates head and tail for non-empty views" {
  assert_eq(
    @nonempty.NonEmpty::from_array([4][:]),
    Some(@nonempty.NonEmpty::singleton(4)),
  )
  assert_eq(
    @nonempty.NonEmpty::from_array([4, 5, 6][:]),
    Some(@nonempty.NonEmpty(4, tail=[5, 6][:])),
  )
}

///|
test "NonEmpty::from_iter - returns None for an empty iterator" {
  let empty : Array[Int32] = []
  debug_inspect(@nonempty.NonEmpty::from_iter(empty.iter()), content="None")
}

///|
test "NonEmpty::from_iter - collects elements in iterator order" {
  assert_eq(
    @nonempty.NonEmpty::from_iter([7, 8, 9].iter()),
    Some(@nonempty.NonEmpty(7, tail=[8, 9][:])),
  )
}

///|
test "NonEmpty::get - returns Some in bounds and None out of bounds" {
  let ne = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  debug_inspect(ne.get(-1), content="None")
  debug_inspect(ne.get(0), content="Some(\"a\")")
  debug_inspect(ne.get(1), content="Some(\"b\")")
  debug_inspect(ne.get(2), content="Some(\"c\")")
  debug_inspect(ne.get(3), content="None")
}

///|
test "NonEmpty::at - accesses head and tail by index" {
  let ne = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  inspect(ne[0], content="a")
  inspect(ne[1], content="b")
  inspect(ne[2], content="c")
}

///|
test "panic_NonEmpty::at - aborts on negative index" {
  let ne = @nonempty.NonEmpty("a", tail=["b"][:])
  ne[-1] |> ignore
}

///|
test "panic_NonEmpty::at - aborts on out-of-bounds index" {
  let ne = @nonempty.NonEmpty("a", tail=["b"][:])
  ne[2] |> ignore
}

///|
test "NonEmpty::set - replaces head without mutating the original" {
  let original = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  let updated = original.set(0, "A")
  debug_inspect(original.to_array(), content="[\"a\", \"b\", \"c\"]")
  debug_inspect(updated.to_array(), content="[\"A\", \"b\", \"c\"]")
}

///|
test "NonEmpty::set - replaces tail element without mutating the original" {
  let original = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  let updated = original.set(2, "C")
  debug_inspect(original.to_array(), content="[\"a\", \"b\", \"c\"]")
  debug_inspect(updated.to_array(), content="[\"a\", \"b\", \"C\"]")
}

///|
test "panic_NonEmpty::set - aborts on out-of-bounds index" {
  let ne = @nonempty.NonEmpty("a", tail=["b"][:])
  ne.set(2, "z") |> ignore
}

///|
test "NonEmpty::split_first - separates head and tail view" {
  let single = @nonempty.NonEmpty::singleton("only")
  let (single_head, single_tail) = single.split_first()
  inspect(single_head, content="only")
  debug_inspect(
    single_tail,
    content=(
      #|<ArrayView: []>
    ),
  )

  let multi = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  let (head, tail) = multi.split_first()
  inspect(head, content="a")
  debug_inspect(
    tail,
    content=(
      #|<ArrayView: ["b", "c"]>
    ),
  )
}

///|
test "NonEmpty::split_last - returns empty init for a singleton" {
  let single = @nonempty.NonEmpty::singleton("only")
  let (init, last) = single.split_last()
  debug_inspect(
    init,
    content=(
      #|<ReadOnlyArray: []>
    ),
  )
  inspect(last, content="only")
}

///|
test "NonEmpty::split_last - separates leading elements and final element" {
  let multi = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  let (init, last) = multi.split_last()
  debug_inspect(
    init,
    content=(
      #|<ReadOnlyArray: ["a", "b"]>
    ),
  )
  inspect(last, content="c")
}

///|
test "NonEmpty::contains - checks head and tail membership" {
  let ne = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  assert_true(ne.contains("a"))
  assert_true(ne.contains("c"))
  assert_false(ne.contains("z"))
}

///|
test "NonEmpty::push - appends without mutating the original" {
  let original = @nonempty.NonEmpty::singleton(1)
  let updated = original.push(2).push(3)
  debug_inspect(original.to_array(), content="[1]")
  debug_inspect(updated.to_array(), content="[1, 2, 3]")
}

///|
test "NonEmpty::pop - returns None for a singleton" {
  let single = @nonempty.NonEmpty::singleton(1)
  debug_inspect(single.pop(), content="None")
}

///|
test "NonEmpty::pop - removes last element without mutating the original" {
  let original = @nonempty.NonEmpty(1, tail=[2, 3][:])
  assert_eq(original.pop(), Some((@nonempty.NonEmpty(1, tail=[2][:]), 3)))
  debug_inspect(original.to_array(), content="[1, 2, 3]")
}

///|
test "NonEmpty::insert - inserts at head, middle, and end without mutating the original" {
  let original = @nonempty.NonEmpty(1, tail=[3][:])
  let at_head = original.insert(0, 0)
  let at_middle = original.insert(1, 2)
  let at_end = original.insert(2, 4)
  debug_inspect(original.to_array(), content="[1, 3]")
  debug_inspect(at_head.to_array(), content="[0, 1, 3]")
  debug_inspect(at_middle.to_array(), content="[1, 2, 3]")
  debug_inspect(at_end.to_array(), content="[1, 3, 4]")
}

///|
test "panic_NonEmpty::insert - aborts on out-of-bounds index" {
  let ne = @nonempty.NonEmpty(1, tail=[2][:])
  ne.insert(3, 9) |> ignore
}

///|
test "NonEmpty::append - appends array view without mutating the original" {
  let original = @nonempty.NonEmpty(1, tail=[2][:])
  let appended = original.append([3, 4][:])
  debug_inspect(original.to_array(), content="[1, 2]")
  debug_inspect(appended.to_array(), content="[1, 2, 3, 4]")
}

///|
test "NonEmpty::concat - concatenates two sequences without mutating either" {
  let left = @nonempty.NonEmpty(1, tail=[2][:])
  let right = @nonempty.NonEmpty(3, tail=[4][:])
  let combined = left.concat(right)
  debug_inspect(left.to_array(), content="[1, 2]")
  debug_inspect(right.to_array(), content="[3, 4]")
  debug_inspect(combined.to_array(), content="[1, 2, 3, 4]")
}

///|
test "NonEmpty::truncate - preserves head when length is less than or equal to 1" {
  let original = @nonempty.NonEmpty(1, tail=[2, 3, 4][:])
  assert_eq(original.truncate(0), @nonempty.NonEmpty::singleton(1))
  assert_eq(original.truncate(1), @nonempty.NonEmpty::singleton(1))
  debug_inspect(original.to_array(), content="[1, 2, 3, 4]")
}

///|
test "NonEmpty::truncate - keeps at most length elements without mutating the original" {
  let original = @nonempty.NonEmpty(1, tail=[2, 3, 4][:])
  debug_inspect(original.truncate(2).to_array(), content="[1, 2]")
  assert_eq(original.truncate(10), original)
  debug_inspect(original.to_array(), content="[1, 2, 3, 4]")
}

///|
test "NonEmpty::rev - reverses singleton, pair, and multi-element sequences" {
  let single = @nonempty.NonEmpty::singleton(9)
  assert_eq(single.rev(), single)

  let pair = @nonempty.NonEmpty(1, tail=[2][:])
  debug_inspect(pair.rev().to_array(), content="[2, 1]")

  let multi = @nonempty.NonEmpty(1, tail=[2, 3, 4][:])
  debug_inspect(multi.rev().to_array(), content="[4, 3, 2, 1]")
  debug_inspect(multi.to_array(), content="[1, 2, 3, 4]")
}

///|
test "NonEmpty::dedup - removes consecutive duplicates without mutating the original" {
  let single = @nonempty.NonEmpty::singleton(1)
  assert_eq(single.dedup(), single)

  let original = @nonempty.NonEmpty(1, tail=[1, 2, 2, 2, 3, 1, 1][:])
  debug_inspect(original.dedup().to_array(), content="[1, 2, 3, 1]")
  debug_inspect(original.to_array(), content="[1, 1, 2, 2, 2, 3, 1, 1]")
}

///|
test "NonEmpty::sort - sorts ascending without mutating the original" {
  let original = @nonempty.NonEmpty(3, tail=[1, 4, 1, 5, 9, 2][:])
  debug_inspect(original.sort().to_array(), content="[1, 1, 2, 3, 4, 5, 9]")
  debug_inspect(original.to_array(), content="[3, 1, 4, 1, 5, 9, 2]")
}

///|
test "NonEmpty::sort_by - sorts with custom comparator without mutating the original" {
  let original = @nonempty.NonEmpty(3, tail=[1, 4, 1, 5][:])
  debug_inspect(
    original.sort_by((a, b) => b.compare(a)).to_array(),
    content="[5, 4, 3, 1, 1]",
  )
  debug_inspect(original.to_array(), content="[3, 1, 4, 1, 5]")
}

///|
test "NonEmpty::map - transforms every element while preserving non-emptiness" {
  let original = @nonempty.NonEmpty(2, tail=[5, 1][:])
  debug_inspect(original.map(x => x * 10).to_array(), content="[20, 50, 10]")
  debug_inspect(original.to_array(), content="[2, 5, 1]")
}

///|
test "NonEmpty::flat_map - flattens mapped non-empty sequences" {
  let original = @nonempty.NonEmpty(2, tail=[5, 1][:])
  let expanded = original.flat_map(x => @nonempty.NonEmpty(x, tail=[-x][:]))
  debug_inspect(expanded.to_array(), content="[2, -2, 5, -5, 1, -1]")
}

///|
test "NonEmpty::zip - pairs elements up to the shorter sequence" {
  let left = @nonempty.NonEmpty(2, tail=[5, 1, 4][:])
  let right = @nonempty.NonEmpty("a", tail=["b"][:])
  debug_inspect(left.zip(right).to_array(), content="[(2, \"a\"), (5, \"b\")]")
}

///|
test "NonEmpty::filter - returns matching elements or an empty array" {
  let ne = @nonempty.NonEmpty(2, tail=[5, 1, 4][:])
  debug_inspect(ne.filter(x => x > 3), content="[5, 4]")
  debug_inspect(ne.filter(x => x > 100), content="[]")
}

///|
test "NonEmpty::fold - accumulates from left to right starting at init" {
  let ne = @nonempty.NonEmpty(2, tail=[5, 1][:])
  inspect(ne.fold(init=10, (acc, x) => acc - x), content="2")
}

///|
test "NonEmpty::reduce - accumulates from left to right starting at head" {
  let single = @nonempty.NonEmpty::singleton(7)
  inspect(single.reduce((acc, x) => acc - x), content="7")

  let multi = @nonempty.NonEmpty(10, tail=[3, 2][:])
  inspect(multi.reduce((acc, x) => acc - x), content="5")
}

///|
test "NonEmpty::minimum and maximum - return extrema for singleton and multi-element sequences" {
  let single = @nonempty.NonEmpty::singleton(4)
  inspect(single.minimum(), content="4")
  inspect(single.maximum(), content="4")

  let multi = @nonempty.NonEmpty(2, tail=[5, 1, 4][:])
  inspect(multi.minimum(), content="1")
  inspect(multi.maximum(), content="5")
}

///|
test "NonEmpty::iter and iter2 - yield elements and zero-based indices" {
  let ne = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  debug_inspect(ne.iter().collect(), content="[\"a\", \"b\", \"c\"]")
  debug_inspect(
    ne.iter2().iter().collect(),
    content="[(0, \"a\"), (1, \"b\"), (2, \"c\")]",
  )
}

///|
test "NonEmpty::each and eachi - visit elements in order with indices" {
  let ne = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  let visited : Array[String] = []
  ne.each(value => visited.push(value))
  debug_inspect(visited, content="[\"a\", \"b\", \"c\"]")

  let indexed : Array[(Int32, String)] = []
  ne.eachi((index, value) => indexed.push((index, value)))
  debug_inspect(indexed, content="[(0, \"a\"), (1, \"b\"), (2, \"c\")]")
}

///|
test "NonEmpty Show, Eq, Compare, and Hash - reflect element order" {
  let a = @nonempty.NonEmpty(1, tail=[2][:])
  let a_same = @nonempty.NonEmpty(1, tail=[2][:])
  let b = @nonempty.NonEmpty(1, tail=[3][:])
  inspect(Show::to_string(a), content="[1, 2]")
  assert_eq(a, a_same)
  assert_true(a < b)
  assert_eq(a.hash(), a_same.hash())
}

///|
test "NonEmpty Copy::copy - recursively copies nested mutable elements" {
  let original = @nonempty.NonEmpty([1, 2], tail=[[3]][:])
  let copied = @copy.Copy::copy(original)
  copied.head.push(99)
  copied.tail[0].push(88)
  debug_inspect(original.to_array(), content="[[1, 2], [3]]")
  debug_inspect(copied.to_array(), content="[[1, 2, 99], [3, 88]]")
}

///|
test "NonEmpty JSON - round trips singleton and multi-element arrays" {
  let single = @nonempty.NonEmpty::singleton(1)
  json_inspect(single.to_json(), content=[1])
  let decoded_single : @nonempty.NonEmpty[Int32] = @json.from_json(
    single.to_json(),
  )
  assert_eq(decoded_single, single)

  let multi = @nonempty.NonEmpty(1, tail=[2, 3][:])
  json_inspect(multi.to_json(), content=[1, 2, 3])
  let decoded_multi : @nonempty.NonEmpty[Int32] = @json.from_json(
    multi.to_json(),
  )
  assert_eq(decoded_multi, multi)
}

///|
test "NonEmpty FromJson - rejects an empty array" {
  let empty_json = @json.parse("[]")
  try (@json.from_json(empty_json) : @nonempty.NonEmpty[Int32]) catch {
    @json.JsonDecodeError((path, message)) => {
      inspect(path.to_string(), content="")
      inspect(message, content="NonEmpty::from_json: expected non-empty array")
    }
  } noraise {
    _ => fail("expected empty array rejection")
  }
}

///|
test "NonEmpty FromJson - rejects a non-array value" {
  let object_json = @json.parse("{\"a\":1}")
  try (@json.from_json(object_json) : @nonempty.NonEmpty[Int32]) catch {
    @json.JsonDecodeError((path, message)) => {
      inspect(path.to_string(), content="")
      inspect(message, content="NonEmpty::from_json: expected array")
    }
  } noraise {
    _ => fail("expected non-array rejection")
  }
}

///|
test "NonEmpty FromJson - reports head index path on decode error" {
  let bad_head = @json.parse("[\"bad\", 2]")
  try (@json.from_json(bad_head) : @nonempty.NonEmpty[Int32]) catch {
    @json.JsonDecodeError((path, _)) => inspect(path.to_string(), content="/0")
  } noraise {
    _ => fail("expected head decode failure")
  }
}

///|
test "NonEmpty FromJson - reports tail index path on decode error" {
  let bad_tail = @json.parse("[1, \"bad\"]")
  try (@json.from_json(bad_tail) : @nonempty.NonEmpty[Int32]) catch {
    @json.JsonDecodeError((path, _)) => inspect(path.to_string(), content="/1")
  } noraise {
    _ => fail("expected tail decode failure")
  }
}
