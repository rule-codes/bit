#if Vector
    public import Bit
    public import Ratio
    public import Cardinal
    public import Difference
    public import Index
    public import Ordinal
    public import Tagged
    public import Magnitude
    import Rational
    extension Bit.Pack {

        @frozen public struct Location: Sendable {

            public let word: Index<Word>

            public let bit: Tagged<Bit, Difference>

            public let mask: Word

            @inlinable
            public init(
                word: Index<Word>,
                bit: Tagged<Bit, Difference>,
                mask: Word
            ) {
                self.word = word
                self.bit = bit
                self.mask = mask
            }

            @inlinable
            public init(
                word: Index<Word>,
                bit: Tagged<Bit, Difference>
            ) {
                self.word = word
                self.bit = bit
                precondition(bit.underlying.polarity != .negative)
                precondition(
                    bit.underlying.magnitude.value.rawValue < UInt(Word.bitWidth),
                    "Bit offset must be less than \(Word.bitWidth), the width of \(Word.self)"
                )
                self.mask = Word(1) << bit.underlying.magnitude.value.rawValue
            }

            @inlinable
            public init(
                index: Index<Bit>,
                bitsPerWord: Ratio<Word, Bit>
            ) {

                _ = Bit.Pack<Word>.bitsPerWordCount(bitsPerWord)
                let wordIndex: Tagged<Word, Ordinal>
                let bitOffset: Tagged<Bit, Difference>
                do throws(Ratio<Word, Bit>.Error) {
                    (wordIndex, bitOffset) = try bitsPerWord.quotientAndRemainder(dividing: index)
                } catch {
                    preconditionFailure("Bit index outside the representable word range: \(error)")
                }
                self.word = wordIndex
                self.bit = bitOffset
                self.mask = Word(1) << bitOffset.underlying.magnitude.value.rawValue
            }

            @inlinable
            public init(
                count: Tagged<Bit, Cardinal>,
                bitsPerWord: Ratio<Word, Bit>
            ) {
                self.init(
                    index: Index<Bit>(
                        _unchecked: Ordinal(count.underlying.rawValue)
                    ),
                    bitsPerWord: bitsPerWord
                )
            }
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
            self.mask = Word(1) << offset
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

    extension Bit.Pack.Location {

        @inlinable
        public func index(
            bitsPerWord: Ratio<Word, Bit>
        ) -> Index<Bit> {
            precondition(bit.underlying.polarity != .negative)
            _ = Bit.Pack<Word>.bitsPerWordCount(bitsPerWord)
            let firstBit: Index<Bit>
            do throws(Ratio<Word, Bit>.Error) {
                firstBit = try bitsPerWord.applying(to: word)
            } catch {
                preconditionFailure("Word index outside the representable bit range: \(error)")
            }
            do throws(Ordinal.Error) {
                return try firstBit + bit
            } catch {
                preconditionFailure("Bit index outside the representable range: \(error)")
            }
        }
    }
#endif
