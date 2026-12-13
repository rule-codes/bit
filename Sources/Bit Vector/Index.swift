#if Vector
    public import Bit
    public import Ratio
    import Cardinal
    import Difference
    public import Index
    import Ordinal
    public import Tagged
    import Magnitude
    import Rational

    extension Index<Bit> {

        @inlinable
        public init<Word: FixedWidthInteger & UnsignedInteger & Sendable>(_ location: Bit.Pack<Word>.Location) {
            precondition(location.bit.underlying.polarity != .negative)
            let width = UInt(Word.bitWidth)
            let word = location.word.underlying.rawValue
            let (product, overflow) = word.multipliedReportingOverflow(by: width)
            let (position, carry) = product.addingReportingOverflow(location.bit.underlying.magnitude.value.rawValue)
            precondition(!overflow && !carry, "Bit index outside the representable range")
            self.init(_unchecked: Ordinal(position))
        }

        @inlinable
        public func location<Word: FixedWidthInteger & UnsignedInteger & Sendable>() -> Bit.Pack<Word>.Location {
            Bit.Pack<Word>.Location(index: self)
        }

        @inlinable
        public func location<Word: FixedWidthInteger & UnsignedInteger & Sendable>(
            bitsPerWord: Ratio<Word, Bit>
        ) -> Bit.Pack<Word>.Location {
            Bit.Pack<Word>.Location(
                index: self,
                bitsPerWord: bitsPerWord
            )
        }
    }
#endif
