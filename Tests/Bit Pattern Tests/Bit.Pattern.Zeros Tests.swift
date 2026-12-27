import Bit
import Bit_Pattern
import Cardinal
import Index
import Ordinal
import Tagged
import Testing

enum `Bit.Pattern.Zeros Tests` {}

extension `Bit.Pattern.Zeros Tests` {
    @Suite
    struct `Clear bit views expose positions ranks and ordered traversal` {

        let sample: UInt8 = 0b1010_1100

        @Test
        func `Clear bit views identify the first and last unoccupied positions`() {
            #expect(Bit.Pattern<UInt8>.Zeros(sample).first == 0)
            #expect(Bit.Pattern<UInt8>.Zeros(sample).last == 6)
            #expect(Bit.Pattern<UInt8>.Zeros(.max).first == nil)
            #expect(Bit.Pattern<UInt8>.Zeros(.max).last == nil)
        }

        @Test
        func `rank counts clear bits below a position`() {
            let zeros = Bit.Pattern<UInt8>.Zeros(sample)
            #expect(zeros.rank(below: 0) == 0)
            #expect(zeros.rank(below: 4) == 2)
            #expect(zeros.rank(below: 8) == 4)
            #expect(zeros.rank(below: 7) == 4)
            #expect(zeros.rank(below: 100) == 4)
            #expect(zeros.rank(below: Index<Bit>(_unchecked: Ordinal(.max))) == 4)
        }

        @Test
        func `select finds the nth clear bit`() {
            let zeros = Bit.Pattern<UInt8>.Zeros(sample)
            #expect(zeros.select(0) == 0)
            #expect(zeros.select(1) == 1)
            #expect(zeros.select(2) == 4)
            #expect(zeros.select(3) == 6)
            #expect(zeros.select(4) == nil)
        }

        @Test
        func `forEach visits clear bits LSB-first`() {
            var visited: [Int] = []
            for element in Bit.Pattern<UInt8>.Zeros(sample) { visited.append(element) }
            #expect(visited == [0, 1, 4, 6])
        }

        @Test
        func `rank0 plus rank1 equals the bound`() {
            let ones = Bit.Pattern<UInt8>.Ones(sample)
            let zeros = Bit.Pattern<UInt8>.Zeros(sample)
            for bound in (UInt(0)...8) {
                let index = Index<Bit>(_unchecked: Ordinal(bound))
                let total = zeros.rank(below: index).add.saturating(ones.rank(below: index))
                #expect(total == Index<Bit>.Count(_unchecked: Cardinal(bound)))
            }
        }
    }
}
