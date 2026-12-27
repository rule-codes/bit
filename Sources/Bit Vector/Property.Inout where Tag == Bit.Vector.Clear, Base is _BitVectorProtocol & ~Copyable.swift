#if Vector
    import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Ownership
    public import Property
    import Tagged

    extension Property.Inout where Tag == Bit.Vector.Clear, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public func range(_ range: Swift::Range<Index<Bit>>) throws(Bit.Vector.Error) {
            try base.value._combine(range) { $0 & ~$1 }
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Clear, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public func all() {
            Base._clear(&base.value)
        }
    }
#endif
