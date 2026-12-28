#if Vector
    public import Bit
    public import Cardinal
    public import Difference
    public import Index
    public import Ordinal
    public import Tagged
    public import Magnitude
    extension Bit.Pack {

        @frozen public struct Location {

            public let word: Index<Word>

            public let bit: Tagged<Bit, Difference>

            public let mask: Word
        }
    }

    extension Bit.Pack.Location {

        @inlinable
        public init(index: Index<Bit>) {
            let width = UInt(Word.bitWidth)
            let position = index.underlying.rawValue
            let offset = position % width
            self.word = Index<Word>(_unchecked: Ordinal(position / width))
            self.bit = Tagged<Bit, Difference>(_unchecked: .positive(Magnitude(Cardinal(offset))))
            self.mask = Word(truncatingIfNeeded: 1) &<< Word(truncatingIfNeeded: offset)
        }

        @inlinable
        public init(count: Tagged<Bit, Cardinal>) {
            self.init(index: Index<Bit>(_unchecked: Ordinal(count.underlying.rawValue)))
        }

        @inlinable
        public func index() -> Index<Bit> {
            Index<Bit>(self)
        }
    }

    extension Bit.Pack.Location: Swift.Equatable where Word: Swift.Equatable {}
    extension Bit.Pack.Location: Swift.Hashable where Word: Swift.Hashable {}
#endif
