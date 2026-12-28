#if Vector
    public import Bit
    public import Cardinal
    import Difference
    import Index
    import Ordinal
    public import Tagged
    import Magnitude
    extension Bit.Pack {

        @frozen public struct Words {

            public let count: Tagged<Word, Cardinal>

            @inlinable
            public init(count: Tagged<Word, Cardinal>) {
                self.count = count
            }
        }
    }

    extension Bit.Pack.Words: Swift.Equatable where Word: Swift.Equatable {}
    extension Bit.Pack.Words: Swift.Hashable where Word: Swift.Hashable {}
#endif
