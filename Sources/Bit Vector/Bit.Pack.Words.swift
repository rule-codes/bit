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

        @frozen public struct Words: Sendable {

            public let count: Tagged<Word, Cardinal>

            @inlinable
            public init(count: Tagged<Word, Cardinal>) {
                self.count = count
            }
        }
    }
#endif
