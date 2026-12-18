///|
test "NonEmpty constructors and conversions" {
  let single = @nonempty.NonEmpty::singleton(10)
  assert_eq(single.length(), 1)
  assert_eq(single.first(), 10)
  assert_eq(single.last(), 10)
  assert_eq(single.to_array(), [10])
  assert_eq(single.to_readonly_array(), [10])

  let source = [2, 3]
  let from_ctor = @nonempty.NonEmpty(1, tail=source[:])
  source[0] = 99
  assert_eq(from_ctor.to_array(), [1, 2, 3])

  let empty_array : Array[Int32] = []
  assert_eq(@nonempty.NonEmpty::from_array(empty_array[:]), None)
  assert_eq(
    @nonempty.NonEmpty::from_array([4, 5, 6][:]),
    Some(@nonempty.NonEmpty(4, tail=[5, 6][:])),
  )

  let empty_iter : Array[Int32] = []
  assert_eq(@nonempty.NonEmpty::from_iter(empty_iter.iter()), None)
  assert_eq(
    @nonempty.NonEmpty::from_iter([7, 8, 9].iter()),
    Some(@nonempty.NonEmpty(7, tail=[8, 9][:])),
  )

  let direct : @nonempty.NonEmpty[Int32] = { head: 1, tail: [2, 3], }
  assert_eq(direct, from_ctor)
}

///|
test "NonEmpty indexing, get, set, and splitting" {
  let ne = @nonempty.NonEmpty("a", tail=["b", "c"][:])
  assert_eq(ne.get(-1), None)
  assert_eq(ne.get(0), Some("a"))
  assert_eq(ne.get(1), Some("b"))
  assert_eq(ne.get(2), Some("c"))
  assert_eq(ne.get(3), None)
  assert_eq(ne[0], "a")
  assert_eq(ne[2], "c")

  let updated = ne.set(0, "A").set(2, "C")
  assert_eq(ne.to_array(), ["a", "b", "c"])
  assert_eq(updated.to_array(), ["A", "b", "C"])

  let (first, rest) = updated.split_first()
  assert_eq(first, "A")
  assert_eq(rest.to_owned(), ["b", "C"])

  let (init, last) = updated.split_last()
  assert_eq(init, ["A", "b"])
  assert_eq(last, "C")

  let single = @nonempty.NonEmpty::singleton("only")
  let (single_init, single_last) = single.split_last()
  assert_eq(single_init, [])
  assert_eq(single_last, "only")
  assert_eq(updated.contains("b"), true)
  assert_eq(updated.contains("z"), false)
}

///|
test "NonEmpty immutable updates preserve non-emptiness and original values" {
  let base = @nonempty.NonEmpty(1)
  assert_eq(base.pop(), None)
  assert_eq(base.to_array(), [1])

  let pushed = base.push(2).push(3)
  assert_eq(base.to_array(), [1])
  assert_eq(pushed.to_array(), [1, 2, 3])
  assert_eq(pushed.pop(), Some((@nonempty.NonEmpty(1, tail=[2][:]), 3)))

  let inserted = @nonempty.NonEmpty(1, tail=[2][:])
    .insert(0, 0)
    .insert(2, 15)
    .insert(4, 20)
  assert_eq(inserted.to_array(), [0, 1, 15, 2, 20])

  let combined = inserted
    .append([30, 40][:])
    .concat(@nonempty.NonEmpty(50, tail=[60][:]))
  assert_eq(combined.to_array(), [0, 1, 15, 2, 20, 30, 40, 50, 60])

  assert_eq(combined.truncate(4).to_array(), [0, 1, 15, 2])
  assert_eq(combined.truncate(100), combined)
  assert_eq(combined.truncate(0).to_array(), [0])
}

///|
test "NonEmpty rev, dedup, and sort" {
  let ne = @nonempty.NonEmpty(1, tail=[2, 3, 4][:])
  assert_eq(ne.rev().to_array(), [4, 3, 2, 1])
  assert_eq(ne.to_array(), [1, 2, 3, 4])

  let pair = @nonempty.NonEmpty(1, tail=[2][:])
  assert_eq(pair.rev().to_array(), [2, 1])

  let single = @nonempty.NonEmpty(9)
  assert_eq(single.rev().to_array(), [9])

  let dup = @nonempty.NonEmpty(1, tail=[1, 2, 2, 2, 3, 1, 1][:])
  assert_eq(dup.dedup().to_array(), [1, 2, 3, 1])
  assert_eq(dup.to_array(), [1, 1, 2, 2, 2, 3, 1, 1])

  let unsorted = @nonempty.NonEmpty(3, tail=[1, 4, 1, 5, 9, 2][:])
  assert_eq(unsorted.sort().to_array(), [1, 1, 2, 3, 4, 5, 9])
  assert_eq(unsorted.sort_by((a, b) => b.compare(a)).to_array(), [
    9, 5, 4, 3, 2, 1, 1,
  ])
  assert_eq(unsorted.to_array(), [3, 1, 4, 1, 5, 9, 2])
}

///|
test "NonEmpty functional operations and iteration" {
  let ne = @nonempty.NonEmpty(2, tail=[5, 1, 4][:])
  assert_eq(ne.map(x => x * 10).to_array(), [20, 50, 10, 40])
  assert_eq(ne.flat_map(x => @nonempty.NonEmpty(x, tail=[-x][:])).to_array(), [
    2, -2, 5, -5, 1, -1, 4, -4,
  ])
  assert_eq(ne.zip(@nonempty.NonEmpty("a", tail=["b"][:])).to_array(), [
    (2, "a"),
    (5, "b"),
  ])
  assert_eq(ne.concat(@nonempty.NonEmpty(9, tail=[8][:])).to_array(), [
    2, 5, 1, 4, 9, 8,
  ])
  assert_eq(ne.filter(x => x > 3), [5, 4])
  assert_eq(ne.filter(x => x > 100), [])
  assert_eq(ne.fold(init=10, (acc, x) => acc + x), 22)
  assert_eq(ne.reduce((acc, x) => acc + x), 12)
  assert_eq(ne.minimum(), 1)
  assert_eq(ne.maximum(), 5)

  assert_eq(ne.iter().collect(), [2, 5, 1, 4])
  assert_eq(ne.iter2().iter().collect(), [(0, 2), (1, 5), (2, 1), (3, 4)])

  let each_out : Array[Int32] = []
  ne.each(value => each_out.push(value))
  assert_eq(each_out, [2, 5, 1, 4])

  let eachi_out : Array[(Int32, Int32)] = []
  ne.eachi((index, value) => eachi_out.push((index, value)))
  assert_eq(eachi_out, [(0, 2), (1, 5), (2, 1), (3, 4)])
}

///|
test "NonEmpty traits: Show, Compare, Hash, Copy, and JSON round-trip" {
  let a = @nonempty.NonEmpty(1, tail=[2][:])
  let b = @nonempty.NonEmpty(1, tail=[3][:])
  assert_eq(Show::to_string(a), "[1, 2]")
  assert_eq(a < b, true)
  assert_eq(a.hash(), @nonempty.NonEmpty(1, tail=[2][:]).hash())

  let nested = @nonempty.NonEmpty([1, 2], tail=[[3]][:])
  let copied = nested.copy()
  copied.head.push(99)
  copied.tail[0].push(88)
  assert_eq(nested.to_array(), [[1, 2], [3]])
  assert_eq(copied.to_array(), [[1, 2, 99], [3, 88]])

  let json = a.to_json()
  assert_eq(json.stringify(), "[1,2]")
  let decoded : @nonempty.NonEmpty[Int32] = @json.from_json(json)
  assert_eq(decoded, a)
}

///|
test "NonEmpty FromJson rejects empty array, non-array, and invalid element with path" {
  let empty_json = @json.parse("[]")
  let empty_result : Result[@nonempty.NonEmpty[Int32], @json.JsonDecodeError] = Ok(
    @json.from_json(empty_json),
  ) catch {
    error => Err(error)
  }
  match empty_result {
    Err(@json.JsonDecodeError((_, message))) =>
      assert_eq(message, "NonEmpty::from_json: expected non-empty array")
    Ok(_) => fail("expected decode failure for empty array")
  }

  let object_json = @json.parse("{\"a\":1}")
  let non_array : Result[@nonempty.NonEmpty[Int32], @json.JsonDecodeError] = Ok(
    @json.from_json(object_json),
  ) catch {
    error => Err(error)
  }
  match non_array {
    Err(@json.JsonDecodeError((_, message))) =>
      assert_eq(message, "NonEmpty::from_json: expected array")
    Ok(_) => fail("expected decode failure for non-array")
  }

  let bad_json = @json.parse("[1, \"bad\"]")
  let bad_element : Result[@nonempty.NonEmpty[Int32], @json.JsonDecodeError] = Ok(
    @json.from_json(bad_json),
  ) catch {
    error => Err(error)
  }
  match bad_element {
    Err(@json.JsonDecodeError((path, _))) => assert_eq(path.to_string(), "/1")
    Ok(_) => fail("expected decode failure for bad element")
  }
}
