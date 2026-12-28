#if Vector
    public import Bit
    public import Cardinal
    import Difference
    import Index
    import Ordinal
    public import Tagged
    import Magnitude
    extension Bit.Pack {

        @frozen public struct Bits {

            public let unused: Tagged<Bit, Cardinal>

            @inlinable
            public init(unused: Tagged<Bit, Cardinal>) {
                self.unused = unused
            }
        }
    }

    extension Bit.Pack.Bits: Swift.Equatable where Word: Swift.Equatable {}
    extension Bit.Pack.Bits: Swift.Hashable where Word: Swift.Hashable {}
#endif
