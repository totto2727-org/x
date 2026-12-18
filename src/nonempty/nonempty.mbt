///|
/// An immutable sequence guaranteed by construction to contain at least one
/// element.
///
/// The first element is stored in `head`, and zero or more subsequent elements
/// are stored in `tail`. Because `head` is always present, operations such as
/// `first`, `last`, `reduce`, `minimum`, and `maximum` always succeed without
/// returning an `Option`. All update operations return a new `NonEmpty` value
/// without mutating the receiver.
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
  head : T
  /// Zero or more elements following `head`.
  tail : ReadOnlyArray[T]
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
  self.tail.each(value => {
    logger.write_string(", ")
    Show::output(value, logger)
  })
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
  Json::array(self.map(ToJson::to_json).to_array())
}

///|
pub extend NonEmpty with ToJson::{to_json}

///|
pub impl[T : @json.FromJson] @json.FromJson for NonEmpty[T] with fn from_json(
  json,
  path,
) {
  match json {
    Array([first, .. rest]) => {
      let head : T = @json.from_json(first, path=path.add_index(0))
      let tail : Array[T] = rest
        .to_owned()
        .mapi((index, item) => {
          @json.from_json(item, path=path.add_index(index + 1))
        })
      { head, tail: ReadOnlyArray::from_array(tail[:]), }
    }
    Array([]) =>
      raise @json.JsonDecodeError(
        (path, "NonEmpty::from_json: expected non-empty array"),
      )
    _ =>
      raise @json.JsonDecodeError((path, "NonEmpty::from_json: expected array"))
  }
}

///|
pub extend NonEmpty with @json.FromJson::{from_json}

///|
/// Creates an immutable non-empty sequence from a required `head` element and
/// an optional `tail` view.
pub fn[T] NonEmpty::NonEmpty(
  head : T,
  tail~ : ArrayView[T] = [],
) -> NonEmpty[T] {
  { head, tail: ReadOnlyArray::from_array(tail), }
}

///|
/// Creates an immutable non-empty sequence containing a single element.
pub fn[T] NonEmpty::singleton(head : T) -> NonEmpty[T] {
  { head, tail: [], }
}

///|
/// Creates a non-empty sequence from an array view, returning `None` if the
/// view is empty.
pub fn[T] NonEmpty::from_array(values : ArrayView[T]) -> NonEmpty[T]? {
  match values {
    [] => None
    [head, .. rest] => Some({ head, tail: ReadOnlyArray::from_array(rest), })
  }
}

///|
/// Creates a non-empty sequence by collecting an iterator, returning `None` if
/// the iterator yields no elements.
pub fn[T] NonEmpty::from_iter(iter : Iter[T]) -> NonEmpty[T]? {
  NonEmpty::from_array(iter.collect()[:])
}

///|
/// Converts the sequence into a newly allocated `Array` containing `head`
/// followed by all elements of `tail`.
pub fn[T] NonEmpty::to_array(self : NonEmpty[T]) -> Array[T] {
  self.iter().collect()
}

///|
/// Converts the sequence into a `ReadOnlyArray` containing `head` followed by
/// all elements of `tail`.
pub fn[T] NonEmpty::to_readonly_array(self : NonEmpty[T]) -> ReadOnlyArray[T] {
  ReadOnlyArray::from_iter(self.iter())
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
/// Returns a new `NonEmpty` sequence with the element at `index` replaced by
/// `value`.
///
/// Aborts if `index` is negative or greater than or equal to `self.length()`.
pub fn[T] NonEmpty::set(
  self : NonEmpty[T],
  index : Int32,
  value : T,
) -> NonEmpty[T] {
  if index == 0 {
    { head: value, tail: self.tail, }
  } else if index > 0 && index < self.length() {
    let target = index - 1
    let tail = ReadOnlyArray::from_iter(
      self.tail
      .iter2()
      .iter()
      .map(entry => {
        let (i, item) = entry
        if i == target {
          value
        } else {
          item
        }
      }),
    )
    { head: self.head, tail, }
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
/// Splits the sequence into a `ReadOnlyArray` of leading elements and the final
/// element.
pub fn[T] NonEmpty::split_last(self : NonEmpty[T]) -> (ReadOnlyArray[T], T) {
  if self.tail.is_empty() {
    ([], self.head)
  } else {
    let last_index = self.tail.length() - 1
    let init = ReadOnlyArray::from_iter(
      Iter::singleton(self.head).concat(self.tail[:last_index].iter()),
    )
    (init, self.tail[last_index])
  }
}

///|
/// Returns `true` if `value` is equal to any element in the sequence.
pub fn[T : Eq] NonEmpty::contains(self : NonEmpty[T], value : T) -> Bool {
  self.head == value || self.tail.contains(value)
}

///|
/// Returns a new `NonEmpty` sequence with `value` appended to the end.
pub fn[T] NonEmpty::push(self : NonEmpty[T], value : T) -> NonEmpty[T] {
  {
    head: self.head,
    tail: ReadOnlyArray::from_iter(
      self.tail.iter().concat(Iter::singleton(value)),
    ),
  }
}

///|
/// Removes the last element and returns `(remaining, popped)`, or `None` when
/// only `head` remains.
pub fn[T] NonEmpty::pop(self : NonEmpty[T]) -> (NonEmpty[T], T)? {
  if self.tail.is_empty() {
    None
  } else {
    let last_index = self.tail.length() - 1
    let remaining : NonEmpty[T] = {
      head: self.head,
      tail: ReadOnlyArray::from_array(self.tail[:last_index]),
    }
    Some((remaining, self.tail[last_index]))
  }
}

///|
/// Returns a new `NonEmpty` sequence with `value` inserted at `index`.
///
/// Aborts if `index` is negative or greater than `self.length()`.
pub fn[T] NonEmpty::insert(
  self : NonEmpty[T],
  index : Int32,
  value : T,
) -> NonEmpty[T] {
  if index == 0 {
    {
      head: value,
      tail: ReadOnlyArray::from_iter(
        Iter::singleton(self.head).concat(self.tail.iter()),
      ),
    }
  } else if index > 0 && index <= self.length() {
    let split = index - 1
    let tail = ReadOnlyArray::from_iter(
      self.tail[:split]
      .iter()
      .concat(Iter::singleton(value))
      .concat(self.tail[split:].iter()),
    )
    { head: self.head, tail, }
  } else {
    abort("NonEmpty index out of bounds: \{index}")
  }
}

///|
/// Returns a new `NonEmpty` sequence with all elements from `other` appended.
pub fn[T] NonEmpty::append(
  self : NonEmpty[T],
  other : ArrayView[T],
) -> NonEmpty[T] {
  {
    head: self.head,
    tail: ReadOnlyArray::from_iter(self.tail.iter().concat(other.iter())),
  }
}

///|
/// Returns a new `NonEmpty` sequence containing all elements of `self` followed
/// by all elements of `other`.
pub fn[T] NonEmpty::concat(
  self : NonEmpty[T],
  other : NonEmpty[T],
) -> NonEmpty[T] {
  {
    head: self.head,
    tail: ReadOnlyArray::from_iter(self.tail.iter().concat(other.iter())),
  }
}

///|
/// Returns a new `NonEmpty` sequence truncated to at most `length` elements
/// while preserving `head`.
///
/// Values of `length <= 1` return a singleton containing only `head`.
pub fn[T] NonEmpty::truncate(self : NonEmpty[T], length : Int32) -> NonEmpty[T] {
  if length <= 1 {
    { head: self.head, tail: [], }
  } else {
    let keep = length - 1
    if keep >= self.tail.length() {
      self
    } else {
      { head: self.head, tail: ReadOnlyArray::from_array(self.tail[:keep]), }
    }
  }
}

///|
/// Returns a new `NonEmpty` sequence with the elements in reverse order.
pub fn[T] NonEmpty::rev(self : NonEmpty[T]) -> NonEmpty[T] {
  match self.tail.rev() {
    [] => self
    [new_head, .. rest] =>
      {
        head: new_head,
        tail: ReadOnlyArray::from_iter(
          rest.iter().concat(Iter::singleton(self.head)),
        ),
      }
  }
}

///|
/// Returns a new `NonEmpty` sequence with consecutive duplicate elements
/// removed while preserving `head`.
pub fn[T : Eq] NonEmpty::dedup(self : NonEmpty[T]) -> NonEmpty[T] {
  if self.tail.is_empty() {
    return self
  }
  let (kept, _) = self.tail.fold(init=([], self.head), (state, value) => {
    let (acc, previous) = state
    if value != previous {
      acc.push(value)
      (acc, value)
    } else {
      (acc, previous)
    }
  })
  { head: self.head, tail: ReadOnlyArray::from_array(kept[:]), }
}

///|
/// Returns a new `NonEmpty` sequence sorted in ascending order.
pub fn[T : Compare] NonEmpty::sort(self : NonEmpty[T]) -> NonEmpty[T] {
  if self.tail.is_empty() {
    return self
  }
  let all = self.to_array()
  all.sort()
  { head: all[0], tail: ReadOnlyArray::from_array(all[1:]), }
}

///|
/// Returns a new `NonEmpty` sequence sorted using `cmp`.
pub fn[T] NonEmpty::sort_by(
  self : NonEmpty[T],
  cmp : (T, T) -> Int32,
) -> NonEmpty[T] {
  if self.tail.is_empty() {
    return self
  }
  let all = self.to_array()
  all.sort_by(cmp)
  { head: all[0], tail: ReadOnlyArray::from_array(all[1:]), }
}

///|
/// Applies `f` to every element and returns a new `NonEmpty` sequence.
pub fn[T, U] NonEmpty::map(
  self : NonEmpty[T],
  f : (T) -> U raise?,
) -> NonEmpty[U] raise? {
  let head = f(self.head)
  let mapped_tail = self.tail[:].to_owned().map(f)
  { head, tail: ReadOnlyArray::from_array(mapped_tail[:]), }
}

///|
/// Applies `f` to every element and flattens the resulting non-empty sequences
/// into a single `NonEmpty` sequence.
pub fn[T, U] NonEmpty::flat_map(
  self : NonEmpty[T],
  f : (T) -> NonEmpty[U] raise?,
) -> NonEmpty[U] raise? {
  let first = f(self.head)
  let mapped_tail = self.tail[:].to_owned().map(f)
  let tail = ReadOnlyArray::from_iter(
    first.tail.iter().concat(mapped_tail.iter().flat_map(item => item.iter())),
  )
  { head: first.head, tail, }
}

///|
/// Pairs corresponding elements of `self` and `other` up to the shorter length.
pub fn[T, U] NonEmpty::zip(
  self : NonEmpty[T],
  other : NonEmpty[U],
) -> NonEmpty[(T, U)] {
  {
    head: (self.head, other.head),
    tail: ReadOnlyArray::from_iter(self.tail.iter().zip(other.tail.iter())),
  }
}

///|
/// Returns an `Array` of elements satisfying `predicate`.
///
/// Because filtering can remove every element, the result is a plain `Array`.
pub fn[T] NonEmpty::filter(
  self : NonEmpty[T],
  predicate : (T) -> Bool raise?,
) -> Array[T] raise? {
  self.to_array().filter(predicate)
}

///|
/// Folds the sequence from left to right starting with `init`.
pub fn[T, U] NonEmpty::fold(
  self : NonEmpty[T],
  init~ : U,
  f : (U, T) -> U raise?,
) -> U raise? {
  self.tail.fold(init=f(init, self.head), f)
}

///|
/// Reduces the sequence from left to right using `head` as the initial
/// accumulator.
pub fn[T] NonEmpty::reduce(
  self : NonEmpty[T],
  f : (T, T) -> T raise?,
) -> T raise? {
  self.tail.fold(init=self.head, f)
}

///|
/// Returns the minimum element according to `Compare`.
pub fn[T : Compare] NonEmpty::minimum(self : NonEmpty[T]) -> T {
  self.tail.fold(init=self.head, (best, value) => {
    if value < best {
      value
    } else {
      best
    }
  })
}

///|
/// Returns the maximum element according to `Compare`.
pub fn[T : Compare] NonEmpty::maximum(self : NonEmpty[T]) -> T {
  self.tail.fold(init=self.head, (best, value) => {
    if value > best {
      value
    } else {
      best
    }
  })
}

///|
/// Calls `f` for each element in order from `head` through `tail`.
pub fn[T] NonEmpty::each(
  self : NonEmpty[T],
  f : (T) -> Unit raise?,
) -> Unit raise? {
  f(self.head)
  self.tail.each(f)
}

///|
/// Calls `f` with the zero-based index and element for each item in order.
pub fn[T] NonEmpty::eachi(
  self : NonEmpty[T],
  f : (Int32, T) -> Unit raise?,
) -> Unit raise? {
  f(0, self.head)
  self.tail.eachi((index, value) => f(index + 1, value))
}

///|
/// Returns an iterator over all elements from `head` through `tail`.
pub fn[T] NonEmpty::iter(self : NonEmpty[T]) -> Iter[T] {
  Iter::singleton(self.head).concat(self.tail.iter())
}

///|
/// Returns an indexed iterator yielding `(index, element)` pairs starting at
/// `0` for `head`.
pub fn[T] NonEmpty::iter2(self : NonEmpty[T]) -> Iter2[Int32, T] {
  self.iter().iter2()
}
