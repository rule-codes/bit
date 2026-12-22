#if Vector
    import Bit_Vector
    import Cardinal
    import Ordinal
    import Ratio
    import Tagged
    import Index
    import Testing

    @Suite struct `Bit.Vector.Dynamic Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    extension `Bit.Vector.Dynamic Tests`.Unit {
        @Test
        func `Append and subscript`() {
            var bits = Bit.Vector.Dynamic()

            bits.append(.one)
            bits.append(.zero)
            bits.append(.one)

            #expect(bits[0] == true)
            #expect(bits[1] == false)
            #expect(bits[2] == true)
            #expect(bits.count == 3)
        }

        @Test
        func `Subscript set`() {
            var bits = Bit.Vector.Dynamic([true, true, true])

            bits[1] = false

            #expect(bits[0] == true)
            #expect(bits[1] == false)
            #expect(bits[2] == true)
        }

        @Test
        func `popLast`() {
            var bits = Bit.Vector.Dynamic([true, false, true])

            let last = bits.popLast()
            #expect(last == true)
            #expect(bits.count == 2)

            let second = bits.popLast()
            #expect(second == false)
            #expect(bits.count == 1)

            let first = bits.popLast()
            #expect(first == true)
            #expect(bits.isEmpty)

            let empty = bits.popLast()
            #expect(empty == nil)
        }

        @Test
        func `removeLast`() {
            var bits = Bit.Vector.Dynamic([true, false])

            bits.removeLast()
            #expect(bits.count == 1)
            #expect(bits[0] == true)
        }

        @Test
        func `removeAll`() {
            var bits = Bit.Vector.Dynamic([true, false, true])

            bits.removeAll()
            #expect(bits.isEmpty)
        }

        @Test
        func `removeAll keeping capacity`() {
            var bits = Bit.Vector.Dynamic(repeating: .one, count: 128)

            bits.removeAll(capacity: .kept)
            #expect(bits.isEmpty)
            #expect(bits == Bit.Vector.Dynamic())

            bits.resize(to: 70, fill: .zero)
            #expect(bits.count == 70)
            #expect(bits.popcount == 0)
        }

        @Test
        func `count and isEmpty`() {
            var bits = Bit.Vector.Dynamic()
            #expect(bits.isEmpty)

            bits.append(.one)
            #expect(bits.count == 1)
            #expect(!bits.isEmpty)
        }

        @Test
        func `first and last`() {
            var bits = Bit.Vector.Dynamic()
            #expect(bits.first == nil)
            #expect(bits.last == nil)

            bits.append(.one)
            #expect(bits.first == true)
            #expect(bits.last == true)

            bits.append(.zero)
            #expect(bits.first == true)
            #expect(bits.last == false)
        }

        @Test
        func `Init from Bool sequence`() {
            let bits = Bit.Vector.Dynamic([true, false, true, false])

            #expect(bits.count == 4)
            #expect(bits[0] == true)
            #expect(bits[1] == false)
            #expect(bits[2] == true)
            #expect(bits[3] == false)
        }

        @Test
        func `Init repeating true`() {
            let bits = Bit.Vector.Dynamic(repeating: .one, count: 5)

            #expect(bits.count == 5)
            for n in (0..<5) {
                let i: Index<Bit> = Index<Bit>(integerLiteral: UInt(n))
                #expect(bits[i] == true)
            }
        }

        @Test
        func `Init repeating false`() {
            let bits = Bit.Vector.Dynamic(repeating: .zero, count: 5)

            #expect(bits.count == 5)
            for n in (0..<5) {
                let i: Index<Bit> = Index<Bit>(integerLiteral: UInt(n))
                #expect(bits[i] == false)
            }
        }

        @Test
        func `toggle`() throws {
            var bits = Bit.Vector.Dynamic([true, false, true])

            try bits.toggle(0)
            try bits.toggle(1)
            try bits.toggle(2)

            #expect(bits[0] == false)
            #expect(bits[1] == true)
            #expect(bits[2] == false)
        }

        @Test
        func `statistic.true and statistic.false`() {
            let bits = Bit.Vector.Dynamic([true, false, true, false, true])

            #expect(bits.statistic.true == 3)
            #expect(bits.statistic.false == 2)
        }

        @Test
        func `all.true and all.false`() {
            let allTrue = Bit.Vector.Dynamic([true, true, true])
            let allFalse = Bit.Vector.Dynamic([false, false, false])
            let mixed = Bit.Vector.Dynamic([true, false, true])

            #expect(allTrue.all.true)
            #expect(!allTrue.all.false)

            #expect(!allFalse.all.true)
            #expect(allFalse.all.false)

            #expect(!mixed.all.true)
            #expect(!mixed.all.false)
        }

        @Test
        func `Iteration`() {
            let bits = Bit.Vector.Dynamic([true, false, true, false])

            var values: [Bool] = []
            for bit in bits {
                values.append(bit)
            }

            #expect(values == [true, false, true, false])
        }

        @Test
        func `Equality`() {
            let a = Bit.Vector.Dynamic([true, false, true])
            let b = Bit.Vector.Dynamic([true, false, true])
            let c = Bit.Vector.Dynamic([true, true, true])

            #expect(a == b)
            #expect(a != c)
        }

        @Test
        func `Description`() {
            let bits = Bit.Vector.Dynamic([true, false, true])
            let desc = bits.description
            #expect(desc.contains("Bit.Vector.Dynamic"))
            #expect(desc.contains("101"))
        }

        @Test
        func `Append Bit type`() {
            var bits = Bit.Vector.Dynamic()
            bits.append(Bit.one)
            bits.append(Bit.zero)
            bits.append(Bit.one)

            #expect(bits.count == 3)
            #expect(bits[0] == true)
            #expect(bits[1] == false)
            #expect(bits[2] == true)
        }

        @Test
        func `Resize grow`() {
            var bits = Bit.Vector.Dynamic([true, false])
            bits.resize(to: 5, fill: .one)

            #expect(bits.count == 5)
            #expect(bits[0] == true)
            #expect(bits[1] == false)
            #expect(bits[2] == true)
            #expect(bits[3] == true)
            #expect(bits[4] == true)
        }

        @Test
        func `Resize shrink`() {
            var bits = Bit.Vector.Dynamic([true, false, true, false, true])
            bits.resize(to: 2)

            #expect(bits.count == 2)
            #expect(bits[0] == true)
            #expect(bits[1] == false)
        }
    }

    extension `Bit.Vector.Dynamic Tests`.`Edge Case` {
        @Test
        func `Empty arrays equal`() {
            let a = Bit.Vector.Dynamic()
            let b = Bit.Vector.Dynamic()
            #expect(a == b)
        }

        @Test
        func `Different lengths not equal`() {
            let a = Bit.Vector.Dynamic([true, false])
            let b = Bit.Vector.Dynamic([true, false, true])
            #expect(a != b)
        }

        @Test
        func `Word boundary: index 63 and 64`() {
            var bits = Bit.Vector.Dynamic(repeating: .zero, count: 100)

            bits[63] = true
            bits[64] = true

            #expect(bits[63] == true)
            #expect(bits[64] == true)
            #expect(bits[62] == false)
            #expect(bits[65] == false)
        }

        @Test
        func `Large array`() {
            var bits = Bit.Vector.Dynamic(repeating: .zero, count: 1000)

            bits[0] = true
            bits[500] = true
            bits[999] = true

            #expect(bits.count == 1000)
            #expect(bits.popcount == 3)
        }

        @Test
        func `Resize fill after removeAll`() {
            var bits = Bit.Vector.Dynamic(repeating: .one, count: 128)
            bits.removeAll()
            bits.resize(to: 128, fill: .one)

            #expect(bits.count == 128)
            #expect(bits.popcount == 128)
        }

        @Test
        func `Resize fill after popLast leaves a spare word`() {
            var bits = Bit.Vector.Dynamic(repeating: .zero, count: 65)
            bits.popLast()
            bits.resize(to: 128, fill: .one)

            #expect(bits.count == 128)
            #expect(bits.popcount == 64)
            #expect(bits[63] == false)
            #expect(bits[64] == true)
            #expect(bits[127] == true)
        }

        @Test
        func `Resize fill after removeLast within a partial word`() {
            var bits = Bit.Vector.Dynamic(repeating: .zero, count: 130)
            for _ in 0..<70 { bits.removeLast() }
            bits.resize(to: 130, fill: .one)

            #expect(bits.count == 130)
            #expect(bits.popcount == 70)
            #expect(bits[59] == false)
            #expect(bits[60] == true)
            #expect(bits[129] == true)
        }

        @Test
        func `Equality and hashing ignore spare words`() throws {
            var kept = Bit.Vector.Dynamic(repeating: .one, count: 128)
            kept.removeAll()
            #expect(kept == Bit.Vector.Dynamic())
            #expect(kept.hashValue == Bit.Vector.Dynamic().hashValue)

            var bounded = Bit.Vector.Bounded(capacity: 256)
            try bounded.append(.one)
            let converted = Bit.Vector.Dynamic(bounded)
            let direct = Bit.Vector.Dynamic([true])
            #expect(converted == direct)
            #expect(converted.hashValue == direct.hashValue)
        }
    }

    extension `Bit.Vector.Dynamic Tests`.Unit {
        @Test
        func `Dynamic initializers, reads and single bit writes`() throws {
            var bits = Bit.Vector.Dynamic(count: 3)
            try bits.set(0)
            try bits.set(2)
            try bits.clear(2)
            #expect(try bits.get(0))
            #expect(try !bits.get(2))
            #expect(throws: Bit.Vector.Dynamic.Error.self) { try bits.get(3) }

            let listed = Bit.Vector.Dynamic([Bit.one, Bit.zero])
            #expect(listed.count == 2)
            #expect(listed.first == true)
        }

        @Test
        func `Dynamic visits its set and clear positions`() {
            var bits = Bit.Vector.Dynamic([true, false, true])

            var ones: [Index<Bit>] = []
            bits.ones.forEach { ones.append($0) }
            #expect(ones == [0, 2])

            var zeros: [Index<Bit>] = []
            bits.zeros.forEach { zeros.append($0) }
            #expect(zeros == [1])
        }

        @Test
        func `Dynamic pops, sets and clears through the word protocol`() {
            var bits = Bit.Vector.Dynamic(count: 3)
            #expect(!bits.any)

            bits.set.all()
            #expect(bits.any)
            #expect(bits.pop.first() == 0)
            #expect(bits.pop.first() == 1)

            bits.clear.all()
            #expect(!bits.any)
            #expect(bits.pop.first() == nil)
        }
    }
#endif
