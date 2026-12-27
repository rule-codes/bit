#if Vector
    import Bit
    import Bit_Vector
    import Cardinal
    import Difference
    import Index
    import Ordinal
    import Tagged
    import Magnitude
    import Testing

    enum `Bit.Pack.Word Width Tests` {}

    extension `Bit.Pack.Word Width Tests` {
        @Suite
        struct `Bits per word is bounded by the word's width` {
            @Test
            func `A pack fills words to their full width`() {
                let count = Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(9)))
                let pack = Bit.Pack<UInt8>(count: count)

                #expect(pack.words.count.underlying.rawValue == 2)
                #expect(pack.bits.unused.underlying.rawValue == 7)
            }

            @Test
            func `A location at the last bit of a word sets the word's top bit`() {
                let location = Bit.Pack<UInt8>.Location(
                    index: Index<Bit>(_unchecked: Ordinal(UInt(15)))
                )

                #expect(location.word.underlying.rawValue == 1)
                #expect(location.mask == 0x80)
                #expect(location.index().underlying.rawValue == 15)
            }
        }
    }
#endif
