#if Vector
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    import Ordinal
    public import Ownership
    public import Property
    import Tagged

    extension Property.Inout where Tag == Bit.Vector.Pop, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public mutating func first() -> Index<Bit>? {
            base.value._popFirst()
        }
    }
#endif
