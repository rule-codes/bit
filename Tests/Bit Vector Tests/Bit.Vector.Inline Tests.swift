#if Vector
    import Bit_Vector
    import Cardinal
    import Ordinal
    import Ratio
    import Tagged
    import Testing

    @Suite struct `Bit.Vector.Inline Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    extension `Bit.Vector.Inline Tests`.Unit {
        @Test
        func `Create empty`() {
            let bits = Bit.Vector.Inline<2>()
            #expect(bits.isEmpty)
            #expect(bits.count == 0)
            #expect(!bits.isFull)
        }

        @Test
        func `Append and subscript`() throws {
            var bits = Bit.Vector.Inline<1>()

            try bits.append(.one)
            try bits.append(.zero)
            try bits.append(.one)

            #expect(bits[0] == true)
            #expect(bits[1] == false)
            #expect(bits[2] == true)
            #expect(bits.count == 3)
        }

        @Test
        func `Overflow throws`() throws {
            var bits = Bit.Vector.Inline<1>()
            for _ in 0..<64 {
                try bits.append(.one)
            }
            #expect(bits.isFull)

            #expect(throws: __BitVectorInlineError.overflow) {
                try bits.append(.one)
            }
        }

        @Test
        func `popLast`() throws {
            var bits = Bit.Vector.Inline<1>()
            try bits.append(.one)
            try bits.append(.zero)

            let last = bits.popLast()
            #expect(last == false)
            #expect(bits.count == 1)

            let first = bits.popLast()
            #expect(first == true)
            #expect(bits.isEmpty)

            #expect(bits.popLast() == nil)
        }

        @Test
        func `set and clear`() throws {
            var bits = try Bit.Vector.Inline<1>(count: 10)

            try bits.set(5)
            #expect(bits[5] == true)

            try bits.clear(5)
            #expect(bits[5] == false)
        }

        @Test
        func `toggle`() throws {
            var bits = try Bit.Vector.Inline<1>(count: 10)

            try bits.toggle(3)
            #expect(bits[3] == true)

            try bits.toggle(3)
            #expect(bits[3] == false)
        }

        @Test
        func `statistic.true and statistic.false`() throws {
            var bits = try Bit.Vector.Inline<1>(count: 5)
            try bits.set(0)
            try bits.set(2)
            try bits.set(4)

            #expect(bits.statistic.true == 3)
            #expect(bits.statistic.false == 2)
        }

        @Test
        func `capacity.maximum and capacity.remaining`() throws {
            var bits = Bit.Vector.Inline<2>()
            try bits.append(.one)
            try bits.append(.zero)

            #expect(bits.capacity.maximum == 128)
            #expect(bits.capacity.remaining == 126)
        }

        @Test
        func `Iteration`() throws {
            var bits = Bit.Vector.Inline<1>()
            try bits.append(.one)
            try bits.append(.zero)
            try bits.append(.one)

            var values: [Bool] = []
            for bit in bits {
                values.append(bit)
            }

            #expect(values == [true, false, true])
        }

        @Test
        func `Equality`() throws {
            var a = Bit.Vector.Inline<1>()
            var b = Bit.Vector.Inline<1>()

            try a.append(.one)
            try a.append(.zero)

            try b.append(.one)
            try b.append(.zero)

            #expect(a == b)

            try b.append(.one)
            #expect(a != b)
        }

        @Test
        func `Description`() throws {
            var bits = Bit.Vector.Inline<1>()
            try bits.append(.one)
            try bits.append(.zero)

            let desc = bits.description
            #expect(desc.contains("Bit.Vector.Inline<1>"))
            #expect(desc.contains("10"))
        }

        @Test
        func `Init with count`() throws {
            let bits = try Bit.Vector.Inline<2>(count: 100)
            #expect(bits.count == 100)
            #expect(bits.popcount == 0)
        }

        @Test
        func `Init repeating true`() throws {
            let bits = try Bit.Vector.Inline<1>(repeating: .one, count: 10)
            #expect(bits.count == 10)
            #expect(bits.popcount == 10)
        }

        @Test
        func `Init repeating false`() throws {
            let bits = try Bit.Vector.Inline<1>(repeating: .zero, count: 10)
            #expect(bits.count == 10)
            #expect(bits.popcount == 0)
        }
    }

    extension `Bit.Vector.Inline Tests`.`Edge Case` {
        @Test
        func `Word boundary`() throws {
            var bits = try Bit.Vector.Inline<2>(count: 100)

            bits[63] = true
            bits[64] = true

            #expect(bits[63] == true)
            #expect(bits[64] == true)
            #expect(bits[62] == false)
            #expect(bits[65] == false)
        }

        @Test
        func `Bounds error`() throws {
            var bits = try Bit.Vector.Inline<1>(count: 5)

            #expect(throws: __BitVectorInlineError.self) {
                try bits.set(10)
            }
        }

        @Test
        func `An insert past the count throws the bounds error`() throws {
            var bits = try Bit.Vector.Inline<1>(count: 5)

            #expect(throws: Bit.Vector.Inline<1>.Error.bounds(index: 6, count: 5)) {
                try bits.insert(.one, at: 6)
            }
            #expect(bits.count == 5)
        }

        @Test
        func `Conversion to Dynamic`() throws {
            var inline = Bit.Vector.Inline<1>()
            try inline.append(.one)
            try inline.append(.zero)
            try inline.append(.one)

            let dynamic = Bit.Vector.Dynamic(inline)
            #expect(dynamic.count == 3)
            #expect(dynamic[0] == true)
            #expect(dynamic[1] == false)
            #expect(dynamic[2] == true)
        }

        @Test
        func `set.all and set.range stop at the count`() throws {
            var bits = try Bit.Vector.Inline<2>(repeating: .zero, count: 3)
            bits.set.all()

            #expect(bits.popcount == 3)
            #expect(bits.statistic.false == 0)
            let allTrue = bits.all.true
            #expect(allTrue)
            #expect(bits == (try Bit.Vector.Inline<2>(repeating: .one, count: 3)))

            var ranged = try Bit.Vector.Inline<2>(repeating: .zero, count: 70)
            ranged.set.range(0..<70)
            #expect(ranged.popcount == 70)
            #expect(ranged == (try Bit.Vector.Inline<2>(repeating: .one, count: 70)))
        }
    }

    extension `Bit.Vector.Inline Tests`.Unit {
        @Test
        func `Inline reads, removes and hashes its bits`() throws {
            var bits = try Bit.Vector.Inline<1>(count: 2)
            try bits.set(1)
            #expect(bits.first == false)
            #expect(bits.last == true)
            #expect(try bits.get(1))
            #expect(throws: Bit.Vector.Inline<1>.Error.self) { try bits.get(2) }
            let isClear = bits.all.false
            #expect(!isClear)

            var same = try Bit.Vector.Inline<1>(count: 2)
            try same.set(1)
            #expect(bits.hashValue == same.hashValue)

            bits.removeLast()
            #expect(bits.count == 1)
            let isClearAfterRemoval = bits.all.false
            #expect(isClearAfterRemoval)

            bits.removeAll()
            #expect(bits.isEmpty)
            #expect(bits.first == nil)
            #expect(bits.last == nil)
        }
    }
#endif
