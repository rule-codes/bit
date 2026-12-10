#if Vector
    public import Bit
    public import Cardinal
    import Difference
    import Index
    import Ordinal
    public import Tagged
    import Magnitude
    import Rational
    extension Bit.Pack {

        @frozen public struct Bits: Sendable {

            public let unused: Tagged<Bit, Cardinal>

            @inlinable
            public init(unused: Tagged<Bit, Cardinal>) {
                self.unused = unused
            }
        }
    }
#endif
