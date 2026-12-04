#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector: _BitVectorProtocol {

        @inlinable
        public subscript(word index: Index<UInt>) -> UInt {
            get { unsafe _words[index] }
            nonmutating set { unsafe _words[index] = newValue }
        }
    }
#endif
