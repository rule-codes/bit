#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector.Bounded: Bit.Vector.`Protocol` {

        @inlinable
        public subscript(word index: Index<UInt>) -> UInt {
            get { _storage[index] }
            set { _storage[index] = newValue }
        }
    }
#endif
