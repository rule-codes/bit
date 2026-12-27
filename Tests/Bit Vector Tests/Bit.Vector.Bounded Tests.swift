#if Vector
    import Bit_Vector
    import Cardinal
    import Ordinal
    import Ratio
    import Tagged
    import Testing

    @Suite struct `Bit.Vector.Bounded Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    extension `Bit.Vector.Bounded Tests`.Unit {
        @Test
        func `Create empty with capacity`() throws {
            let bits = Bit.Vector.Bounded(capacity: 100)
            #expect(bits.isEmpty)
            #expect(bits.count == 0)
            #expect(!bits.isFull)
        }

        @Test
        func `Append and subscript`() throws {
            var bits = Bit.Vector.Bounded(capacity: 64)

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
            var bits = Bit.Vector.Bounded(capacity: 2)
            try bits.append(.one)
            try bits.append(.zero)

            #expect(throws: __BitVectorBoundedError.overflow) {
                try bits.append(.one)
            }
        }

        @Test
        func `popLast`() throws {
            var bits = Bit.Vector.Bounded(capacity: 64)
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
            var bits = try Bit.Vector.Bounded(capacity: 20, repeating: .zero, count: 10)

            try bits.set(5)
            #expect(bits[5] == true)

            try bits.clear(5)
            #expect(bits[5] == false)
        }

        @Test
        func `toggle`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 20, repeating: .zero, count: 10)

            try bits.toggle(3)
            #expect(bits[3] == true)

            try bits.toggle(3)
            #expect(bits[3] == false)
        }

        @Test
        func `statistic.true and statistic.false`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 64, repeating: .zero, count: 5)
            try bits.set(0)
            try bits.set(2)
            try bits.set(4)

            #expect(bits.statistic.true == 3)
            #expect(bits.statistic.false == 2)
        }

        @Test
        func `capacity.maximum and capacity.remaining`() throws {
            var bits = Bit.Vector.Bounded(capacity: 128)
            try bits.append(.one)
            try bits.append(.zero)

            #expect(bits.capacity.maximum == 128)
            #expect(bits.capacity.remaining == 126)
        }

        @Test
        func `Iteration`() throws {
            var bits = Bit.Vector.Bounded(capacity: 64)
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
            var a = Bit.Vector.Bounded(capacity: 64)
            var b = Bit.Vector.Bounded(capacity: 64)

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
            var bits = Bit.Vector.Bounded(capacity: 64)
            try bits.append(.one)
            try bits.append(.zero)

            let desc = bits.description
            #expect(desc.contains("Bit.Vector.Bounded"))
            #expect(desc.contains("10"))
        }
    }

    extension `Bit.Vector.Bounded Tests`.`Edge Case` {
        @Test
        func `Word boundary`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 128, repeating: .zero, count: 100)

            bits[63] = true
            bits[64] = true

            #expect(bits[63] == true)
            #expect(bits[64] == true)
            #expect(bits[62] == false)
            #expect(bits[65] == false)
        }

        @Test
        func `Bounds error`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 64, repeating: .zero, count: 5)

            #expect(throws: __BitVectorBoundedError.self) {
                try bits.set(10)
            }
        }

        @Test
        func `ones and zeros stop at the count`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 128, repeating: .zero, count: 3)
            try bits.set(1)

            #expect(Array(bits.zeros) == [0, 2])
            #expect(Array(bits.ones) == [1])
        }

        @Test
        func `Full capacity`() throws {
            var bits = Bit.Vector.Bounded(capacity: 2)
            try bits.append(.one)
            try bits.append(.one)
            #expect(bits.isFull)
        }

        @Test
        func `set.all and set.range stop at the count`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 128, repeating: .zero, count: 3)
            bits.set.all()

            #expect(bits.popcount == 3)
            #expect(bits.statistic.false == 0)
            #expect(bits.all.true)
            #expect(bits == (try Bit.Vector.Bounded(capacity: 128, repeating: .one, count: 3)))

            var ranged = try Bit.Vector.Bounded(capacity: 128, repeating: .zero, count: 70)
            ranged.set.range(0..<70)
            #expect(ranged.popcount == 70)
            #expect(ranged == (try Bit.Vector.Bounded(capacity: 128, repeating: .one, count: 70)))
        }
    }

    extension `Bit.Vector.Bounded Tests`.Unit {
        @Test
        func `Bounded initializers keep the count and reject an overflow`() throws {
            let counted = try Bit.Vector.Bounded(capacity: 8, count: 3)
            #expect(counted.count == 3)
            #expect(counted.first == false)

            let listed = try Bit.Vector.Bounded(capacity: 8, [true, false, true])
            #expect(listed.count == 3)
            #expect(listed.first == true)
            #expect(listed.last == true)

            #expect(throws: Bit.Vector.Bounded.Error.self) {
                try Bit.Vector.Bounded(capacity: 2, count: 3)
            }
        }

        @Test(arguments: [0, 1, 64, 65])
        func `a vector made by its count alone is full and holds only zeros`(count: UInt) throws {
            let count = Index<Bit>.Count(count)
            let bits = Bit.Vector.Bounded(count: count)
            #expect(bits.count == count)
            #expect(bits.capacity.maximum == count)
            #expect(bits.popcount == .zero)
            #expect(bits == (try Bit.Vector.Bounded(capacity: count, count: count)))
        }

        @Test
        func `Bounded reads, removes and hashes its bits`() throws {
            var bits = try Bit.Vector.Bounded(capacity: 8, [false, true])
            #expect(try bits.get(1))
            #expect(throws: Bit.Vector.Bounded.Error.self) { try bits.get(2) }
            #expect(!bits.all.false)
            #expect(bits.hashValue == (try Bit.Vector.Bounded(capacity: 8, [false, true])).hashValue)

            bits.removeLast()
            #expect(bits.count == 1)
            #expect(bits.all.false)

            bits.removeAll()
            #expect(bits.isEmpty)
            #expect(bits.first == nil)
            #expect(bits.last == nil)
        }
    }
#endif
