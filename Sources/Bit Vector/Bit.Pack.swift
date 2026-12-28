#if Vector
    public import Bit
    public import Cardinal
    import Index
    import Ordinal
    public import Tagged

    extension Bit {

        @frozen public struct Pack<Word: FixedWidthInteger & UnsignedInteger & Sendable> {

            public let words: Words

            public let bits: Bits
        }
    }

    extension Bit.Pack {

        @inlinable
        public init(count: Tagged<Bit, Cardinal>) {
            let width = UInt(Word.bitWidth)
            let total = count.underlying.rawValue
            let remaining = total % width
            let wordCount = total / width &+ (remaining > 0 ? 1 : 0)
            self.words = Words(count: Tagged<Word, Cardinal>(_unchecked: Cardinal(wordCount)))
            self.bits = Bits(
                unused: Tagged<Bit, Cardinal>(_unchecked: Cardinal(remaining > 0 ? width - remaining : 0))
            )
        }
    }

    extension Bit.Pack {

        @inlinable
        static func _extent(_ count: Tagged<Bit, Cardinal>) -> Int {
            Int(clamping: Self(count: count).words.count)
        }

        @inlinable
        static func _zeros(_ count: Tagged<Bit, Cardinal>) -> ContiguousArray<Word> {
            ContiguousArray(repeating: 0, count: _extent(count))
        }

        @inlinable
        static func _capacity(words: Int) -> Tagged<Bit, Cardinal> {
            let width = UInt(Word.bitWidth)
            return Tagged<Bit, Cardinal>(_unchecked: Cardinal(Swift.min(UInt(clamping: words), .max / width) &* width))
        }
    }

    extension Bit.Pack: Swift.Equatable where Word: Swift.Equatable {}
    extension Bit.Pack: Swift.Hashable where Word: Swift.Hashable {}
#endif
