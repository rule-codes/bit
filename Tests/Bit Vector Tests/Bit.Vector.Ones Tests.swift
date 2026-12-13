#if Vector
    import Bit_Vector
    import Index
    import Testing

    @Suite struct `Bit.Vector.Ones Tests` {

        @Test
        func `Static ones and zeros cover every word`() {
            var bits = Bit.Vector.Static<2>()
            bits[1] = true
            bits[64] = true
            bits[127] = true

            #expect(Array(bits.ones) == [1, 64, 127])
            #expect(bits.ones.bit == .one)
            #expect(bits.zeros.bit == .zero)
            #expect(Array(bits.zeros).count == 125)
            #expect(bits.zeros.first(maximum: 128) == 0)
            #expect(bits.ones.first(maximum: 128) == 1)
            #expect(bits.ones.first(maximum: 1) == nil)
        }

        @Test
        func `Inline ones stop at the count`() throws {
            var bits = try Bit.Vector.Inline<2>(repeating: .one, count: 70)
            try bits.clear(3)

            #expect(Array(bits.ones).count == 69)
            #expect(Array(bits.zeros) == [3])
        }

        @Test
        func `Bounded zeros find the first vacant index below a limit`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 130, repeating: .one, count: 130)
            #expect(bits.zeros.first(maximum: 130) == nil)

            try bits.clear(65)
            #expect(bits.zeros.first(maximum: 130) == 65)
            #expect(bits.zeros.first(maximum: 65) == nil)
        }

        @Test
        func `The sequence iterator yields every bit in order`() throws {
            var bits = Bit.Vector.Dynamic()
            bits.append(.one)
            bits.append(.zero)
            bits.append(.one)

            var iterator = bits.makeIterator()
            #expect(iterator.next() == true)
            #expect(iterator.next() == false)
            #expect(iterator.next() == true)
            #expect(iterator.next() == nil)
        }
    }
#endif
