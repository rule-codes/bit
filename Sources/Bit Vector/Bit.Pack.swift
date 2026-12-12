#if Vector
    public import Bit
    public import Ratio
    public import Cardinal
    import Difference
    import Index
    import Ordinal
    public import Tagged
    import Magnitude
    import Rational

    extension Bit {

        @frozen public struct Pack<Word: FixedWidthInteger & UnsignedInteger & Sendable>: Sendable {

            public let words: Words

            public let bits: Bits

            @inlinable
            public init(
                count: Tagged<Bit, Cardinal>,
                bitsPerWord: Ratio<Word, Bit>
            ) {

                let bitsPerWordRaw = Self.bitsPerWordCount(bitsPerWord)
                let wordCount: Tagged<Word, Cardinal>
                let remainingBits: Tagged<Bit, Cardinal>
                do throws(Ratio<Word, Bit>.Error) {
                    (wordCount, remainingBits) = try bitsPerWord.quotientAndRemainder(dividing: count)
                } catch {
                    preconditionFailure("Bit count outside the representable word range: \(error)")
                }
                let hasPartialWord = remainingBits.underlying.rawValue > 0
                let roundedWordCount: Tagged<Word, Cardinal>
                if hasPartialWord {
                    roundedWordCount = wordCount + .one
                } else {
                    roundedWordCount = wordCount
                }
                self.words = Words(count: roundedWordCount)
                let bitsPerWordCount = Tagged<Bit, Cardinal>(
                    _unchecked: Cardinal(bitsPerWordRaw)
                )
                self.bits = Bits(
                    unused: hasPartialWord
                        ? Tagged<Bit, Cardinal>(
                            _unchecked: Cardinal(
                                bitsPerWordCount.underlying.rawValue
                                    - remainingBits.underlying.rawValue
                            )
                        )
                        : Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(0)))
                )
            }
        }
    }

    extension Bit.Pack {

        @inlinable
        public init(count: Tagged<Bit, Cardinal>) {
            let width = UInt(Word.bitWidth)
            let total = count.underlying.rawValue
            let remaining = total % width
            let wordCount = total / width + (remaining > 0 ? 1 : 0)
            self.words = Words(count: Tagged<Word, Cardinal>(_unchecked: Cardinal(wordCount)))
            self.bits = Bits(
                unused: Tagged<Bit, Cardinal>(_unchecked: Cardinal(remaining > 0 ? width - remaining : 0))
            )
        }
    }

    extension Bit.Pack {

        @usableFromInline
        static func bitsPerWordCount(_ bitsPerWord: Ratio<Word, Bit>) -> UInt {
            let count: UInt
            do throws(Ratio<Word, Bit>.Error) {
                count = try bitsPerWord.integer(as: UInt.self)
            } catch {
                preconditionFailure("Bits per word is not a whole number of bits: \(error)")
            }
            precondition(
                count > 0 && count <= UInt(Word.bitWidth),
                "Bits per word must be from 1 through \(Word.bitWidth), the width of \(Word.self)"
            )
            return count
        }

        @inlinable
        public static var width: Tagged<Bit, Cardinal> {
            Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(Word.bitWidth)))
        }
    }
#endif
