#if Vector
    import Carrier
    public import Index
    public import Iterator
    import Ordinal
    import Sequence
    import Tagged

    extension Bit.Vector.Zeros.View: Iterable {

        public typealias Element = Index<Bit>

        @_implements(Iterable,Iterator)
        public typealias IterableIterator = Iterator::Iterator.Materializing<Self>

        @inlinable
        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        public borrowing func iterableMakeIterator()
            -> Iterator::Iterator.Materializing<Self>
        {
            Iterator::Iterator.Materializing(copy self)
        }

        @inlinable
        @_lifetime(copy self)
        public borrowing func makeIterator() -> Self {
            copy self
        }
    }

    extension Bit.Vector.Zeros.View {

        @inline(always)
        @inlinable
        public func forEach(_ body: (Index<Bit>) -> Void) {
            var iterator: Self = makeIterator()
            while let element = iterator.next() {
                body(element)
            }
        }
    }
#endif
