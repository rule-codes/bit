# bit

Use this package when a value is a single binary digit and should be typed as one rather than as `Swift.Bool`: start from `Bit`, convert at the edges with `Bit.init(_:)` and `Swift.Bool.init(_:)`, and enable the `Finite` trait to treat `Bit` as a two-element finite type or the `Algebra` trait to compute with it as a Boolean algebra or as the field `Bit.z2`. For a mask or field of several bits inside a fixed-width integer use swift-bit-pattern, and for a set of bit positions use swift-bitset.

Use this package when you need a sequence of bits addressed by position, packed one bit per position into machine words. Pick the variant by how its length is known. When every position up to a fixed capacity is live, use `Bit.Vector` (heap-allocated, `~Copyable`, capacity chosen at run time) or `Bit.Vector.Static<wordCount>` (inline, copyable, capacity fixed at compile time). When the vector has a length that grows and shrinks, use `Bit.Vector.Dynamic` (unbounded), `Bit.Vector.Bounded` (capacity chosen at run time) or `Bit.Vector.Inline<wordCount>` (inline, capacity fixed at compile time). Code that works on any of these at the word level goes through `Bit.Vector.Protocol`. For a set of small integers with insert, remove and membership, use swift-bitset. For the bits of one fixed-width integer, use swift-bit-pattern. The `Bit Pack` target places bit positions in words: `Bit.Pack`, `Ratio.bitsPerWord` and `Index<Bit>.location(bitsPerWord:)`.

## Laws

- `Bit.one` corresponds to `true` and `Bit.zero` to `false`; converting either way and back returns the original value.
- `Bit` occupies exactly one byte (size and stride).
- `Bit.allCases` and the `Finite.Enumerable` ordinals agree on the order `Bit.zero` (ordinal 0), then `Bit.one` (ordinal 1); `Bit.count` is 2.
- `Bit.init(_unchecked:ordinal:)` does not validate its ordinal: 0 gives `Bit.zero` and every other ordinal gives `Bit.one`.
- Two arithmetic structures are provided and must not be confused. The Boolean structure (`Algebra.Monoid<Bit>`, `Algebra.Semilattice<Bit>`, `Algebra.Semiring<Bit>.Commutative`, `Algebra.Lattice<Bit>`) adds with OR and multiplies with AND: `.disjunction` has identity `Bit.zero`, `.conjunction` has identity `Bit.one`. The field `Bit.z2` adds with XOR and multiplies with AND.
- `Algebra.Lattice<Bit>` orders `Bit.zero` below `Bit.one`: join is OR, meet is AND, bottom is `Bit.zero`, top is `Bit.one`. It satisfies absorption, distributivity and complementation (each element's complement is the other case).
- In `Bit.z2` every element is its own additive inverse; `Bit.one` is its own reciprocal, and asking for the reciprocal of `Bit.zero` throws.

### Bit vectors

- Position `i` is bit `i % UInt.bitWidth` of word `i / UInt.bitWidth`, least significant bit first. `word(at:)`, `withUnsafeWords` and `withUnsafeMutableWords` expose this layout.
- The fixed-capacity variants and the variants with a length mean different things by `isEmpty` and `isFull`. For `Bit.Vector` and `Bit.Vector.Static<wordCount>`, `isEmpty` means no bit is set and `isFull` means every bit is set. For `Bit.Vector.Dynamic`, `Bit.Vector.Bounded` and `Bit.Vector.Inline<wordCount>`, `isEmpty` means the count is zero and `isFull` means the count has reached capacity.
- `Bit.Vector.Static<wordCount>.capacity` and the maximum capacity of `Bit.Vector.Inline<wordCount>` are `wordCount * UInt.bitWidth`.
- `bitCapacity` from `Bit.Vector.Protocol` is the capacity for `Bit.Vector` and `Bit.Vector.Static<wordCount>` and the count for the variants with a length, so the protocol's word-level operations (`set.all()`, `set.range(_:)`, `popcount`, `allTrue`) never reach past the count.
- `Bit.Vector` writes through its subscript and `toggle(_:)` without `mutating`, so a `let` binding can be written, and every borrow sees the change.
- The subscript traps on an index at or past the capacity (`Bit.Vector`) or the count (the variants with a length). The throwing `get`, `set`, `clear` and `toggle` methods throw for that same index instead of trapping. `append` on `Bit.Vector.Bounded` and `Bit.Vector.Inline<wordCount>` throws once the count reaches capacity, and their initialisers throw when the requested count is above capacity. `Bit.Vector.Dynamic.append` never fails.
- In the variants with a length, `popLast`, `removeLast` and `removeAll` clear the bits they give up, so positions at or past the count read as zero.
- On `Bit.Vector.Dynamic`, `set.returning(_:)` and `clear.returning(_:)` return the bit's value from before the write. `toggle.returning(_:)` returns the value after the write.
- `set.range(_:)` and `clear.range(_:)` write the half-open range and leave every other bit alone. An empty range does nothing. A non-empty range whose upper bound is past `bitCapacity` traps.
- `resize(to:fill:)` keeps the bits below the smaller of the old and new count. `fill` applies only to the positions it adds, and shrinking drops the positions past the new count.
- `ones` and `zeros` yield indices in ascending order. Iterating a variant with a length yields one `Bool` per position, from index zero up to the count. For `Bit.Vector` and `Bit.Vector.Static<wordCount>`, `ones` and `zeros` cover every position below capacity. For `Bit.Vector.Dynamic`, `Bit.Vector.Bounded` and `Bit.Vector.Inline<wordCount>` they cover positions below the count.
- `all.true` and `all.false` are both true for an empty vector. `statistic.false` is the count minus `statistic.true`.
- Equality and hashing of `Bit.Vector.Dynamic`, `Bit.Vector.Bounded` and `Bit.Vector.Inline<wordCount>` compare the count and the bits below it. Capacity and spare storage are not compared.
- `take()` returns the current contents and leaves an empty vector of the same capacity in its place: all bits zero for `Bit.Vector`, count zero for `Bit.Vector.Bounded`.
- Converting a `Bit.Vector.Bounded` or `Bit.Vector.Inline<wordCount>` to `Bit.Vector.Dynamic` keeps the count and every bit below it.
