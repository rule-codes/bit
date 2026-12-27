import Bit
import Bit_Pattern
import Testing

enum `Bit.Pattern.Mask Tests` {}

extension `Bit.Pattern.Mask Tests` {
    @Suite
    struct `Bit masks select positions and obey set operations` {

        @Test
        func `low and high bit masks select contiguous positions`() {
            #expect(Bit.Pattern<UInt8>.Mask.low(4).underlying == 0b0000_1111)
            #expect(Bit.Pattern<UInt8>.Mask.high(4).underlying == 0b1111_0000)
            #expect(Bit.Pattern<UInt8>.Mask.low(0) == .zero)
            #expect(Bit.Pattern<UInt8>.Mask.low(8) == .ones)
        }

        @Test
        func `low and high take any count and equal the bits counted one by one`() {
            for count in UInt(0)...8 {
                let low = (0..<8).reduce(UInt8(0)) { $1 < count ? $0 | 1 << $1 : $0 }
                #expect(Bit.Pattern<UInt8>.Mask.low(Index<Bit>.Count(count)).underlying == low)
                #expect(Bit.Pattern<UInt8>.Mask.high(Index<Bit>.Count(count)).underlying == low.mirrored)
            }
            for count in [9, UInt(Int.max), UInt(Int.max) + 1, .max] {
                #expect(Bit.Pattern<UInt8>.Mask.low(Index<Bit>.Count(count)) == .ones)
                #expect(Bit.Pattern<UInt8>.Mask.high(Index<Bit>.Count(count)) == .ones)
            }
        }

        @Test
        func `a position outside the word selects no bit`() {
            #expect(Bit.Pattern<UInt8>.Mask.bit(7).underlying == 0b1000_0000)
            #expect(Bit.Pattern<UInt8>.Mask.bit(8) == .zero)
            #expect(Bit.Pattern<UInt8>.Mask.bit(Index<Bit>(_unchecked: Ordinal(.max))) == .zero)
        }

        @Test
        func `Single position masks contain exactly their selected bit`() {
            let bit3 = Bit.Pattern<UInt8>.Mask.bit(3)
            #expect(bit3.underlying == 0b0000_1000)
            #expect(Bit.Pattern<UInt8>.Mask.low(4).contains(bit3))
            #expect(!Bit.Pattern<UInt8>.Mask.high(4).contains(bit3))
            #expect(Bit.Pattern<UInt8>.Mask.low(4).intersects(bit3))
            #expect(bit3.popcount == 1)
            #expect(!bit3.isEmpty)
        }

        @Test
        func `selector operations follow set semantics`() {
            let low = Bit.Pattern<UInt8>.Mask.low(4)
            let high = Bit.Pattern<UInt8>.Mask.high(4)
            #expect((low | high) == .ones)
            #expect((low & high) == .zero)
            #expect((low ^ high) == .ones)
            #expect(~low == high)
        }

        @Test
        func `shifts move bits and give zero at the width or more`() {
            let one = Bit.Pattern<UInt8>.Mask.bit(0)
            #expect((one << 3).underlying == 0b0000_1000)
            #expect((Bit.Pattern<UInt8>.Mask.ones >> 4) == .low(4))
            #expect((one << 7).underlying == 0b1000_0000)
            #expect((one << 8) == .zero)
            #expect((Bit.Pattern<UInt8>.Mask.ones >> 8) == .zero)
            #expect((Bit.Pattern<UInt8>.Mask.ones << 200) == .zero)
        }

        @Test
        func `compound assignments match the binary operators`() {
            var mask = Bit.Pattern<UInt8>.Mask.low(4)
            mask <<= 2
            #expect(mask.underlying == 0b0011_1100)
            mask >>= 1
            #expect(mask.underlying == 0b0001_1110)
            mask &= .low(4)
            #expect(mask.underlying == 0b0000_1110)
            mask |= .bit(7)
            #expect(mask.underlying == 0b1000_1110)
            mask ^= .bit(1)
            #expect(mask.underlying == 0b1000_1100)
        }

        @Test
        func `rotations wrap bits around the width`() {
            let mask = Bit.Pattern<UInt8>.Mask(0b1100_0011)
            #expect(mask.rotated(left: 2).underlying == 0b0000_1111)
            #expect(mask.rotated(right: 2).underlying == 0b1111_0000)
            #expect(mask.rotated(left: 8) == mask)
        }

        @Test
        func `a mask describes itself in hexadecimal`() {
            #expect(Bit.Pattern<UInt8>.Mask(0b1100_0011).description == "0xC3")
        }
    }
}

extension UInt8 {
    fileprivate var mirrored: UInt8 {
        (0..<8).reduce(0) { $0 << 1 | self >> $1 & 1 }
    }
}
