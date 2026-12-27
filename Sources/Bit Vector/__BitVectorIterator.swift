#if Vector
    public import Index
    import Ordinal
    import Tagged

    // UNFROZEN: traversal state is an implementation detail and may change
    public struct __BitVectorIterator<Base: Bit.Vector.`Protocol`> {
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

    extension __BitVectorIterator: Sendable where Base: Sendable {}

    extension __BitVectorIterator: Swift::IteratorProtocol, Iterator::Iterator.`Protocol` {

        @inlinable
        public mutating func next() -> Bool? {
            guard _offset < _count else { return nil }
            defer { _offset += 1 }
            return _base._holds(Index<Bit>(_unchecked: Ordinal(_offset)))
        }
    }
#endif
