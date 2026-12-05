#if Vector
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    public import Ownership
    import Property
    import Tagged

    extension _BitVectorProtocol where Self: ~Copyable {

        /// The words that hold the `count` bits.
        @usableFromInline
        var _wordExtent: Int {
            Int(bitPattern: Bit.Pack<UInt>(count: count, bitsPerWord: .width).words.count)
        }

        @usableFromInline
        static func _word(_ offset: Int) -> Index<UInt> {
            Index<UInt>(_unchecked: Ordinal(UInt(offset)))
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public var popcount: Index<Bit>.Count {
            var total: UInt = 0
            (0..<_wordExtent).forEach { offset in
                total += UInt(self[word: Self._word(offset)].nonzeroBitCount)
            }
            return Tagged<Bit, Cardinal>(_unchecked: Cardinal(total))
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        var _isClear: Bool {
            (0..<_wordExtent).allSatisfy { offset in self[word: Self._word(offset)] == 0 }
        }

        @usableFromInline
        var _isSet: Bool {
            popcount == count
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        static func _clear(_ vector: inout Self) {
            (0..<vector._wordExtent).forEach { offset in
                vector[word: _word(offset)] = 0
            }
        }

        @usableFromInline
        static func _set(_ vector: inout Self) {
            let pack = Bit.Pack<UInt>(count: vector.count, bitsPerWord: .width)
            let extent = vector._wordExtent
            (0..<extent).forEach { offset in
                vector[word: _word(offset)] = ~0
            }
            if pack.bits.unused > .zero && extent > 0 {
                vector[word: _word(extent - 1)] = ~0 >> pack.bits.unused
            }
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        mutating func _popFirst() -> Index<Bit>? {
            for offset in 0..<_wordExtent {
                let w = self[word: Self._word(offset)]
                if w != 0 {
                    let location = Bit.Pack<UInt>.Location(
                        word: Self._word(offset),
                        bit: .init(Difference(exactly: w.trailingZeroBitCount))
                    )
                    self[word: Self._word(offset)] = w & (w &- 1)
                    let globalIndex = location.index(bitsPerWord: .width)
                    guard globalIndex < count else { return nil }
                    return globalIndex
                }
            }
            return nil
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public var any: Bool { !_isClear }

        @available(*, deprecated, message: "rewrite: any == false")
        @inlinable
        public var allFalse: Bool { any == false }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public var pop: Property<Bit.Vector.Pop, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Pop, Self>.Inout(&self)
            }
            mutating _modify {
                var accessor = Property<Bit.Vector.Pop, Self>.Inout(&self)
                yield &accessor
            }
        }

        @available(*, deprecated, message: "rewrite: pop.first()")
        @inlinable
        public mutating func popFirst() -> Index<Bit>? {
            pop.first()
        }

        @inlinable
        public var `set`: Property<Bit.Vector.Set, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Set, Self>.Inout(&self)
            }
            mutating _modify {
                var accessor = Property<Bit.Vector.Set, Self>.Inout(&self)
                yield &accessor
            }
        }

        @inlinable
        public var clear: Property<Bit.Vector.Clear, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Clear, Self>.Inout(&self)
            }
            mutating _modify {
                var accessor = Property<Bit.Vector.Clear, Self>.Inout(&self)
                yield &accessor
            }
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Pop, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public mutating func first() -> Index<Bit>? {
            base.value._popFirst()
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Set, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public mutating func all() {
            Base._set(&base.value)
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Clear, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public mutating func all() {
            Base._clear(&base.value)
        }
    }
#endif
