#if Vector
    import Carrier
    public import Index
    public import Ordinal
    public import Tagged

    extension Bit.Vector.Dynamic: Bit.Vector.`Protocol` {

        @inlinable
        public subscript(word index: Index<UInt>) -> UInt {
            get { _storage[Int(bitPattern: index)] }
            set { _storage[Int(bitPattern: index)] = newValue }
            _modify { yield &_storage[Int(bitPattern: index)] }
        }
    }
#endif
