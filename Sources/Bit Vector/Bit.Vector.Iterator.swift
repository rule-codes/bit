#if Vector
    public import Index
    import Ordinal
    import Tagged

    extension Bit.Vector {

        /// The iterator of `Bit.Vector.Bounded`, `Bit.Vector.Inline` and
        /// `Bit.Vector.Dynamic` as a `Swift.Sequence`: their bits in order, as `Bool`.
        public struct Iterator<Base: Bit.Vector.`Protocol`> {
            @usableFromInline
            let _base: Base

            @usableFromInline
            let _count: UInt

            @usableFromInline
            var _offset: UInt

            @inlinable
            init(_ base: Base) {
                self._base = base
                self._count = base.count.underlying.rawValue
                self._offset = 0
            }
        }
    }

    extension Bit.Vector.Iterator: Sendable where Base: Sendable {}

    extension Bit.Vector.Iterator: Swift::IteratorProtocol, Iterator::Iterator.`Protocol` {

        @inlinable
        public mutating func next() -> Bool? {
            guard _offset < _count else { return nil }
            defer { _offset += 1 }
            return _base[Index<Bit>(_unchecked: Ordinal(_offset))]
        }
    }
#endif
