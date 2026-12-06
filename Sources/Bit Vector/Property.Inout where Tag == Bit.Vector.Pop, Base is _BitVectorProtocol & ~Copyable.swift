#if Vector


    extension Property.Inout where Tag == Bit.Vector.Pop, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public mutating func first() -> Index<Bit>? {
            base.value._popFirst()
        }
    }
#endif
