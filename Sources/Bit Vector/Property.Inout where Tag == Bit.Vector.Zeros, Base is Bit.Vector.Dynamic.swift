#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Ownership
    public import Property
    import Tagged

    extension Property.Inout where Tag == Bit.Vector.Zeros, Base == Bit.Vector.Dynamic {

        @inlinable
        public func forEach(_ body: (Index<Bit>) -> Void) {
            let vector = base.value
            for offset in vector._offsets() {
                var word = ~vector._load(offset)
                while word != 0 {
                    let index = Index<Bit>(_word: offset, bit: word.trailingZeroBitCount)
                    if index < vector.count {
                        body(index)
                    }
                    word &= word &- 1
                }
            }
        }
    }
#endif
