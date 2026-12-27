#if Vector
    public import Bit
    import Cardinal
    import Difference
    public import Index
    import Ordinal
    public import Tagged
    import Magnitude

    extension Index<Bit> {

        @inlinable
        init(_word offset: Int, bit: Int) {
            self.init(_unchecked: Ordinal(UInt(bitPattern: offset &* UInt.bitWidth &+ bit)))
        }

        @inlinable
        public init<Word: FixedWidthInteger & UnsignedInteger & Sendable>(_ location: Bit.Pack<Word>.Location) {
            let first = location.word.underlying.rawValue &* UInt(Word.bitWidth)
            self.init(_unchecked: Ordinal(first &+ location.bit.underlying.magnitude.value.rawValue))
        }

        @inlinable
        public func location<Word: FixedWidthInteger & UnsignedInteger & Sendable>() -> Bit.Pack<Word>.Location {
            Bit.Pack<Word>.Location(index: self)
        }
    }
#endif
