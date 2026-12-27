#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector: _BitVectorProtocol {

        @inlinable
        public subscript(word index: Index<UInt>) -> UInt {
            get {
                let offset = Int(bitPattern: index)
                unsafe precondition(offset >= 0 && offset < _words.count)
                return unsafe _words[offset]
            }
            nonmutating set {
                let offset = Int(bitPattern: index)
                unsafe precondition(offset >= 0 && offset < _words.count)
                unsafe _words[offset] = newValue
            }
        }
    }
#endif
