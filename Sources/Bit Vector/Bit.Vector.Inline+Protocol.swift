#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector.Inline: Bit.Vector.`Protocol` {

        @inlinable
        public subscript(word index: Index<UInt>) -> UInt {
            get { _storage[Int(bitPattern: index)] }
            _modify { yield &_storage[Int(bitPattern: index)] }
        }
    }
#endif
