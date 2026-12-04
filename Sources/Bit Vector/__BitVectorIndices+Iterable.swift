#if Vector
    public import Index
    public import Iterator
    import Sequence

    extension __BitVectorIndices: Iterable {

        public typealias Element = Index<Bit>

        @_implements(Iterable,Iterator)
        public typealias IterableIterator = Iterator::Iterator.Materializing<Self>

        @inlinable
        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        public borrowing func iterableMakeIterator() -> Iterator::Iterator.Materializing<Self> {
            Iterator::Iterator.Materializing(copy self)
        }
    }
#endif
