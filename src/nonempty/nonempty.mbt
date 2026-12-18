///|
/// A growable sequence guaranteed by construction to contain at least one
/// element.
///
/// The first element is stored in `head`, and zero or more subsequent elements
/// are stored in `tail`. Because `head` is always present, operations such as
/// `first`, `last`, `reduce`, `minimum`, and `maximum` always succeed without
/// returning an `Option`.
///
/// JSON encoding uses a standard JSON array `[head, ...tail]`, and JSON
/// decoding rejects non-array values and empty arrays.
///
/// ```mbt check
/// test {
///   let values = @nonempty.NonEmpty(1, tail=[2, 3])
///   assert_eq(values.first(), 1)
///   assert_eq(values.last(), 3)
///   assert_eq(values.length(), 3)
/// }
/// ```
#derive(Debug, Eq, Compare, Hash)
pub(all) struct NonEmpty[T] {
  /// The guaranteed first element of the sequence.
  mut head : T
  /// Zero or more elements following `head`.
  tail : Array[T]
}

///|
pub extend NonEmpty with Eq::{equal, not_equal}

///|
pub extend NonEmpty with Compare::{compare}

///|
pub extend NonEmpty with Hash::{hash, hash_combine}

///|
pub extend NonEmpty with Debug::{to_repr}

///|
pub impl[T : Show] Show for NonEmpty[T] with fn output(self, logger) {
  logger.write_char('[')
  Show::output(self.head, logger)
  for value in self.tail {
    logger.write_string(", ")
    Show::output(value, logger)
  }
  logger.write_char(']')
}

///|
pub extend NonEmpty with Show::{output}

///|
pub impl[T : @copy.Copy] @copy.Copy for NonEmpty[T] with fn copy(self) {
  { head: @copy.Copy::copy(self.head), tail: @copy.Copy::copy(self.tail), }
}

///|
pub extend NonEmpty with @copy.Copy::{copy}

///|
pub impl[T : ToJson] ToJson for NonEmpty[T] with fn to_json(self) {
  let items = Array(capacity=1 + self.tail.length())
  items.push(ToJson::to_json(self.head))
  for value in self.tail {
    items.push(ToJson::to_json(value))
  }
  Json::array(items)
}

///|
pub extend NonEmpty with ToJson::{to_json}

///|
pub impl[T : @json.FromJson] @json.FromJson for NonEmpty[T] with fn from_json(
  json,
  path,
) {
  match json {
    Array(items) => {
      guard !items.is_empty() else {
        raise @json.JsonDecodeError(
          (path, "NonEmpty::from_json: expected non-empty array"),
        )
      }
      let head : T = @json.from_json(items[0], path=path.add_index(0))
      let tail = Array(capacity=items.length() - 1)
      for i in 1..<items.length() {
        tail.push(@json.from_json(items[i], path=path.add_index(i)))
      }
      { head, tail, }
    }
    _ =>
      raise @json.JsonDecodeError((path, "NonEmpty::from_json: expected array"))
  }
}

///|
pub extend NonEmpty with @json.FromJson::{from_json}

///|
/// Creates a non-empty sequence from a required `head` element and an optional
/// `tail` view.
///
/// The `tail` view is copied into a fresh backing array so later mutations do
/// not alias the caller's array.
pub fn[T] NonEmpty::NonEmpty(
  head : T,
  tail~ : ArrayView[T] = [],
) -> NonEmpty[T] {
  { head, tail: tail.to_owned(), }
}

///|
/// Creates a non-empty sequence containing a single element.
pub fn[T] NonEmpty::singleton(head : T) -> NonEmpty[T] {
  { head, tail: [], }
}

///|
/// Creates a non-empty sequence from an array view, returning `None` if the
/// view is empty.
pub fn[T] NonEmpty::from_array(values : ArrayView[T]) -> NonEmpty[T]? {
  if values.is_empty() {
    None
  } else {
    Some({ head: values[0], tail: values[1:].to_owned(), })
  }
}

///|
/// Creates a non-empty sequence by collecting an iterator, returning `None` if
/// the iterator yields no elements.
pub fn[T] NonEmpty::from_iter(iter : Iter[T]) -> NonEmpty[T]? {
  let mut head : T? = None
  let tail : Array[T] = []
  for value in iter {
    match head {
      None => head = Some(value)
      Some(_) => tail.push(value)
    }
  }
  match head {
    Some(first) => Some({ head: first, tail, })
    None => None
  }
}

///|
/// Converts the sequence into a newly allocated `Array` containing `head`
/// followed by all elements of `tail`.
pub fn[T] NonEmpty::to_array(self : NonEmpty[T]) -> Array[T] {
  let result = Array(capacity=1 + self.tail.length())
  result.push(self.head)
  result.append(self.tail[:])
  result
}

///|
/// Returns the total number of elements, which is always at least `1`.
pub fn[T] NonEmpty::length(self : NonEmpty[T]) -> Int32 {
  1 + self.tail.length()
}

///|
/// Returns the first element (`head`).
pub fn[T] NonEmpty::first(self : NonEmpty[T]) -> T {
  self.head
}

///|
/// Returns the last element, or `head` when `tail` is empty.
pub fn[T] NonEmpty::last(self : NonEmpty[T]) -> T {
  self.tail.last().unwrap_or(self.head)
}

///|
/// Returns the element at `index`, or `None` if `index` is negative or out of
/// bounds.
pub fn[T] NonEmpty::get(self : NonEmpty[T], index : Int32) -> T? {
  if index < 0 {
    None
  } else if index == 0 {
    Some(self.head)
  } else {
    self.tail.get(index - 1)
  }
}

///|
/// Returns the element at `index`.
///
/// Aborts if `index` is negative or greater than or equal to `self.length()`.
#alias("_[_]")
pub fn[T] NonEmpty::at(self : NonEmpty[T], index : Int32) -> T {
  if index == 0 {
    self.head
  } else if index > 0 {
    self.tail[index - 1]
  } else {
    abort("NonEmpty index out of bounds: \{index}")
  }
}

///|
/// Replaces the element at `index` with `value`.
///
/// Aborts if `index` is negative or greater than or equal to `self.length()`.
#alias("_[_]=_")
pub fn[T] NonEmpty::set(self : NonEmpty[T], index : Int32, value : T) -> Unit {
  if index == 0 {
    self.head = value
  } else if index > 0 {
    self.tail[index - 1] = value
  } else {
    abort("NonEmpty index out of bounds: \{index}")
  }
}

///|
/// Returns `(head, tail[:])`.
pub fn[T] NonEmpty::split_first(self : NonEmpty[T]) -> (T, ArrayView[T]) {
  (self.head, self.tail[:])
}

///|
/// Splits the sequence into a newly allocated array of leading elements and the
/// final element.
pub fn[T] NonEmpty::split_last(self : NonEmpty[T]) -> (Array[T], T) {
  if self.tail.is_empty() {
    ([], self.head)
  } else {
    let last_index = self.tail.length() - 1
    let init = Array(capacity=1 + last_index)
    init.push(self.head)
    init.append(self.tail[:last_index])
    (init, self.tail[last_index])
  }
}

///|
/// Returns `true` if `value` is equal to any element in the sequence.
pub fn[T : Eq] NonEmpty::contains(self : NonEmpty[T], value : T) -> Bool {
  self.head == value || self.tail.contains(value)
}

///|
/// Appends `value` to the end of the sequence.
pub fn[T] NonEmpty::push(self : NonEmpty[T], value : T) -> Unit {
  self.tail.push(value)
}

///|
/// Removes and returns the last element from `tail`, or returns `None` when
/// only `head` remains.
pub fn[T] NonEmpty::pop(self : NonEmpty[T]) -> T? {
  self.tail.pop()
}

///|
/// Inserts `value` at `index`, shifting subsequent elements to the right.
///
/// Aborts if `index` is negative or greater than `self.length()`.
pub fn[T] NonEmpty::insert(
  self : NonEmpty[T],
  index : Int32,
  value : T,
) -> Unit {
  if index == 0 {
    let old_head = self.head
    self.head = value
    self.tail.insert(0, old_head)
  } else if index > 0 {
    self.tail.insert(index - 1, value)
  } else {
    abort("NonEmpty index out of bounds: \{index}")
  }
}

///|
/// Appends all elements from `other` to the end of the sequence.
pub fn[T] NonEmpty::append(self : NonEmpty[T], other : ArrayView[T]) -> Unit {
  self.tail.append(other)
}

///|
/// Appends all elements from another `NonEmpty` sequence to the end of `self`.
pub fn[T] NonEmpty::append_nonempty(
  self : NonEmpty[T],
  other : NonEmpty[T],
) -> Unit {
  self.tail.push(other.head)
  self.tail.append(other.tail[:])
}

///|
/// Truncates the sequence to at most `length` elements while preserving `head`.
///
/// Values of `length <= 1` clear `tail` and leave only `head`.
pub fn[T] NonEmpty::truncate(self : NonEmpty[T], length : Int32) -> Unit {
  if length <= 1 {
    self.tail.clear()
  } else {
    self.tail.truncate(length - 1)
  }
}

///|
/// Reverses the elements of the sequence in place.
pub fn[T] NonEmpty::reverse(self : NonEmpty[T]) -> Unit {
  if !self.tail.is_empty() {
    let old_head = self.head
    self.tail.rev_in_place()
    self.head = self.tail[0]
    let last = self.tail.length() - 1
    for i in 0..<last {
      self.tail[i] = self.tail[i + 1]
    }
    self.tail[last] = old_head
  }
}

///|
/// Returns a new `NonEmpty` sequence with the elements in reverse order.
pub fn[T] NonEmpty::rev(self : NonEmpty[T]) -> NonEmpty[T] {
  if self.tail.is_empty() {
    { head: self.head, tail: [], }
  } else {
    let tail_len = self.tail.length()
    let new_head = self.tail[tail_len - 1]
    let new_tail = Array(capacity=tail_len)
    for i = tail_len - 2; i >= 0; i = i - 1 {
      new_tail.push(self.tail[i])
    }
    new_tail.push(self.head)
    { head: new_head, tail: new_tail, }
  }
}

///|
/// Removes consecutive duplicate elements in place while preserving `head`.
pub fn[T : Eq] NonEmpty::dedup(self : NonEmpty[T]) -> Unit {
  if self.tail.is_empty() {
    return
  }
  let kept : Array[T] = []
  let mut previous = self.head
  for value in self.tail {
    if value != previous {
      kept.push(value)
      previous = value
    }
  }
  self.tail.clear()
  self.tail.append(kept[:])
}

///|
/// Sorts the sequence in ascending order in place.
pub fn[T : Compare] NonEmpty::sort(self : NonEmpty[T]) -> Unit {
  if self.tail.is_empty() {
    return
  }
  let all = self.to_array()
  all.sort()
  self.head = all[0]
  for i in 1..<all.length() {
    self.tail[i - 1] = all[i]
  }
}

///|
/// Sorts the sequence in place using `cmp`.
pub fn[T] NonEmpty::sort_by(self : NonEmpty[T], cmp : (T, T) -> Int32) -> Unit {
  if self.tail.is_empty() {
    return
  }
  let all = self.to_array()
  all.sort_by(cmp)
  self.head = all[0]
  for i in 1..<all.length() {
    self.tail[i - 1] = all[i]
  }
}

///|
/// Applies `f` to every element and returns a new `NonEmpty` sequence.
pub fn[T, U] NonEmpty::map(
  self : NonEmpty[T],
  f : (T) -> U raise?,
) -> NonEmpty[U] raise? {
  { head: f(self.head), tail: self.tail.map(f), }
}

///|
/// Applies `f` to every element and flattens the resulting non-empty sequences
/// into a single `NonEmpty` sequence.
pub fn[T, U] NonEmpty::flat_map(
  self : NonEmpty[T],
  f : (T) -> NonEmpty[U] raise?,
) -> NonEmpty[U] raise? {
  let first = f(self.head)
  let tail = first.tail.copy()
  for value in self.tail {
    let next = f(value)
    tail.push(next.head)
    tail.append(next.tail[:])
  }
  { head: first.head, tail, }
}

///|
/// Pairs corresponding elements of `self` and `other` up to the shorter length.
pub fn[T, U] NonEmpty::zip(
  self : NonEmpty[T],
  other : NonEmpty[U],
) -> NonEmpty[(T, U)] {
  let tail_len = if self.tail.length() < other.tail.length() {
    self.tail.length()
  } else {
    other.tail.length()
  }
  let tail = Array(capacity=tail_len)
  for i in 0..<tail_len {
    tail.push((self.tail[i], other.tail[i]))
  }
  { head: (self.head, other.head), tail, }
}

///|
/// Returns a new `NonEmpty` sequence containing all elements of `self` followed
/// by all elements of `other`.
pub fn[T] NonEmpty::concat(
  self : NonEmpty[T],
  other : NonEmpty[T],
) -> NonEmpty[T] {
  let tail = Array(capacity=self.tail.length() + 1 + other.tail.length())
  tail.append(self.tail[:])
  tail.push(other.head)
  tail.append(other.tail[:])
  { head: self.head, tail, }
}

///|
/// Returns an `Array` of elements satisfying `predicate`.
///
/// Because filtering can remove every element, the result is a plain `Array`.
pub fn[T] NonEmpty::filter(
  self : NonEmpty[T],
  predicate : (T) -> Bool raise?,
) -> Array[T] raise? {
  let result : Array[T] = []
  if predicate(self.head) {
    result.push(self.head)
  }
  for value in self.tail {
    if predicate(value) {
      result.push(value)
    }
  }
  result
}

///|
/// Folds the sequence from left to right starting with `init`.
pub fn[T, U] NonEmpty::fold(
  self : NonEmpty[T],
  init~ : U,
  f : (U, T) -> U raise?,
) -> U raise? {
  let mut acc = f(init, self.head)
  for value in self.tail {
    acc = f(acc, value)
  }
  acc
}

///|
/// Reduces the sequence from left to right using `head` as the initial
/// accumulator.
pub fn[T] NonEmpty::reduce(
  self : NonEmpty[T],
  f : (T, T) -> T raise?,
) -> T raise? {
  let mut acc = self.head
  for value in self.tail {
    acc = f(acc, value)
  }
  acc
}

///|
/// Returns the minimum element according to `Compare`.
pub fn[T : Compare] NonEmpty::minimum(self : NonEmpty[T]) -> T {
  let mut best = self.head
  for value in self.tail {
    if value < best {
      best = value
    }
  }
  best
}

///|
/// Returns the maximum element according to `Compare`.
pub fn[T : Compare] NonEmpty::maximum(self : NonEmpty[T]) -> T {
  let mut best = self.head
  for value in self.tail {
    if value > best {
      best = value
    }
  }
  best
}

///|
/// Calls `f` for each element in order from `head` through `tail`.
pub fn[T] NonEmpty::each(
  self : NonEmpty[T],
  f : (T) -> Unit raise?,
) -> Unit raise? {
  f(self.head)
  for value in self.tail {
    f(value)
  }
}

///|
/// Calls `f` with the zero-based index and element for each item in order.
pub fn[T] NonEmpty::eachi(
  self : NonEmpty[T],
  f : (Int32, T) -> Unit raise?,
) -> Unit raise? {
  f(0, self.head)
  for index, value in self.tail {
    f(index + 1, value)
  }
}

///|
/// Returns an iterator over all elements from `head` through `tail`.
pub fn[T] NonEmpty::iter(self : NonEmpty[T]) -> Iter[T] {
  let mut index = 0
  Iter::new(() => {
    if index >= 1 + self.tail.length() {
      None
    } else {
      let value = if index == 0 { self.head } else { self.tail[index - 1] }
      index += 1
      Some(value)
    }
  })
}

///|
/// Returns an indexed iterator yielding `(index, element)` pairs starting at
/// `0` for `head`.
pub fn[T] NonEmpty::iter2(self : NonEmpty[T]) -> Iter2[Int32, T] {
  let mut index = 0
  Iter2::new(() => {
    if index >= 1 + self.tail.length() {
      None
    } else {
      let current = index
      let value = if current == 0 { self.head } else { self.tail[current - 1] }
      index += 1
      Some((current, value))
    }
  })
}
