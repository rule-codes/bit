#if Vector
    import Bit_Vector
    import Cardinal
    import Index
    import Iterator
    import Ordinal
    import Tagged
    import Standard_Library_Extensions_Test_Support
    import Testing

    enum `Bit.Vector Tests` {}

    extension `Bit.Vector Tests` {
        @Suite
        struct Test {
            @Test
            func `Create empty vector`() {
                let bits = Bit.Vector(capacity: .zero)
                #expect(bits.capacity == .zero)
                #expect(bits.isEmpty == true)
                #expect(bits.popcount == .zero)
            }

            @Test
            func `Create and access bits`() {
                let capacity: Index<Bit>.Count = 100
                let bits = Bit.Vector(capacity: capacity)
                #expect(bits.capacity == capacity)
                #expect(bits.isEmpty == true)

                bits[0] = true
                bits[42] = true
                bits[99] = true

                #expect(bits[0] == true)
                #expect(bits[1] == false)
                #expect(bits[42] == true)
                #expect(bits[99] == true)

                let expectedPopcount: Index<Bit>.Count = 3
                #expect(bits.popcount == expectedPopcount)
            }

            @Test
            func `Clear all bits`() {
                let capacity: Index<Bit>.Count = 128
                var bits = Bit.Vector(capacity: capacity)

                bits[0] = true
                bits[64] = true
                bits[127] = true

                let expectedPopcount: Index<Bit>.Count = 3
                #expect(bits.popcount == expectedPopcount)

                bits.clear.all()
                #expect(bits.isEmpty == true)
                #expect(bits.popcount == .zero)
            }

            @Test
            func `Set all bits`() {
                let capacity: Index<Bit>.Count = 100
                var bits = Bit.Vector(capacity: capacity)
                bits.set.all()
                #expect(bits.popcount == capacity)
                #expect(bits.isFull == true)
            }

            @Test
            func `Iterate set bits`() {
                let capacity: Index<Bit>.Count = 200
                let bits = Bit.Vector(capacity: capacity)

                bits[5] = true
                bits[100] = true
                bits[150] = true

                var visited: [Index<Bit>] = []
                var ones = bits.ones
                while let element = ones.next() { visited.append(element) }

                #expect(visited.count == 3)
                let expected0: Index<Bit> = 5
                let expected1: Index<Bit> = 100
                let expected2: Index<Bit> = 150
                #expect(visited[0] == expected0)
                #expect(visited[1] == expected1)
                #expect(visited[2] == expected2)
            }

            @Test
            func `Iterate clear bits`() {
                let capacity: Index<Bit>.Count = 10
                let bits = Bit.Vector(capacity: capacity)

                bits[2] = true
                bits[7] = true

                var visited: [Index<Bit>] = []
                var zeros = bits.zeros
                while let element = zeros.next() { visited.append(element) }

                #expect(visited.count == 8)
                let expected0: Index<Bit> = 0
                let expected1: Index<Bit> = 1
                #expect(visited[0] == expected0)
                #expect(visited[1] == expected1)
            }

            @Test
            func `iterableMakeIterator holds across the vector's lifetime`() {
                let capacity: Index<Bit>.Count = 16
                let bits = Bit.Vector(capacity: capacity)
                bits[3] = true
                bits[9] = true

                let onesView = bits.ones
                var m = onesView.iterableMakeIterator()
                var visited: [Index<Bit>] = []
                for _ in 0..<16 {
                    let span = m.next(maximumCount: Cardinal(UInt.max))
                    if span.isEmpty { break }
                    for index in span.indices {
                        visited.append(span[index])
                    }
                }

                #expect(visited.count == 2)
                let expected0: Index<Bit> = 3
                let expected1: Index<Bit> = 9
                #expect(visited[0] == expected0)
                #expect(visited[1] == expected1)
            }
        }
    }

    extension `Bit.Vector Tests` {
        @Suite(.serialized) struct `Bounds Safety` {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension `Bit.Vector Tests`.`Bounds Safety`.Unit {
        @Test
        func `subscript get at the last valid index does not trap`() {
            let bits = Bit.Vector(capacity: 8)
            #expect(bits[7] == false)
        }

        @Test
        func `subscript set at the last valid index does not trap`() {
            let bits = Bit.Vector(capacity: 8)
            bits[7] = true
            #expect(bits[7] == true)
        }
    }

    extension `Bit.Vector Tests`.`Bounds Safety`.`Edge Case` {
        @Test(.hang)
        func `subscript get traps when index is out of bounds`() async {
            await #expect(processExitsWith: .failure) {
                let bits = Bit.Vector(capacity: 8)
                _ = bits[8]
            }
        }

        @Test(.hang)
        func `subscript set traps when index is out of bounds`() async {
            await #expect(processExitsWith: .failure) {
                let bits = Bit.Vector(capacity: 8)
                bits[8] = true
            }
        }

        @Test
        func `set.range up to the capacity does not trap`() throws {
            var bits = Bit.Vector(capacity: 8)
            let lower: Index<Bit> = 0
            let upper: Index<Bit> = 8
            try bits.set.range(lower..<upper)
            let expectedPopcount: Index<Bit>.Count = 8
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `set.range refuses a range that passes the capacity and changes nothing`() {
            var bits = Bit.Vector(capacity: 8)
            bits[2] = true
            #expect(throws: Bit.Vector.Error.bounds(index: 9, count: 8)) { try bits.set.range(0..<9) }
            #expect(bits.popcount == 1)
            #expect(bits[2])
        }

        @Test
        func `clear.range refuses a range that passes the capacity and changes nothing`() {
            var bits = Bit.Vector(capacity: 8)
            bits[2] = true
            #expect(throws: Bit.Vector.Error.bounds(index: 9, count: 8)) { try bits.clear.range(0..<9) }
            #expect(bits.popcount == 1)
            #expect(bits[2])
        }
    }

    @Suite struct `Bit.Vector.Static Tests` {
        @Test
        func `Static capacity`() {
            var bits = Bit.Vector.Static<2>()
            let expectedCapacity: Index<Bit>.Count = 128
            #expect(Bit.Vector.Static<2>.capacity == expectedCapacity)
            #expect(bits.isEmpty == true)

            bits[0] = true
            bits[127] = true

            let expectedPopcount: Index<Bit>.Count = 2
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `Static is copyable`() {
            var original = Bit.Vector.Static<1>()

            original[0] = true
            original[63] = true

            let copy = original
            #expect(copy[0] == true)
            #expect(copy[63] == true)

            original[0] = false
            #expect(original[0] == false)
            #expect(copy[0] == true)
        }

        @Test
        func `set.range single word`() throws {
            var bits = Bit.Vector.Static<4>()
            let lower: Index<Bit> = 3
            let upper: Index<Bit> = 7
            try bits.set.range(lower..<upper)

            #expect(bits[2] == false)
            #expect(bits[3] == true)
            #expect(bits[4] == true)
            #expect(bits[5] == true)
            #expect(bits[6] == true)
            #expect(bits[7] == false)

            let expectedPopcount: Index<Bit>.Count = 4
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `set.range multi word`() throws {
            var bits = Bit.Vector.Static<4>()
            let lower: Index<Bit> = 60
            let upper: Index<Bit> = 130
            try bits.set.range(lower..<upper)

            #expect(bits[59] == false)
            #expect(bits[60] == true)
            #expect(bits[64] == true)
            #expect(bits[100] == true)
            #expect(bits[129] == true)
            #expect(bits[130] == false)

            let expectedPopcount: Index<Bit>.Count = 70
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `set.range empty range`() throws {
            var bits = Bit.Vector.Static<4>()
            let lower: Index<Bit> = 5
            try bits.set.range(lower..<lower)
            #expect(bits.isEmpty == true)
        }

        @Test
        func `set.range full word boundary`() throws {
            var bits = Bit.Vector.Static<4>()
            let lower: Index<Bit> = 0
            let upper: Index<Bit> = 64
            try bits.set.range(lower..<upper)

            let expectedPopcount: Index<Bit>.Count = 64
            #expect(bits.popcount == expectedPopcount)
            #expect(bits[0] == true)
            #expect(bits[63] == true)
            #expect(bits[64] == false)
        }

        @Test
        func `clear.range single word`() throws {
            var bits = Bit.Vector.Static<4>()
            bits.set.all()

            let lower: Index<Bit> = 10
            let upper: Index<Bit> = 20
            try bits.clear.range(lower..<upper)

            #expect(bits[9] == true)
            #expect(bits[10] == false)
            #expect(bits[19] == false)
            #expect(bits[20] == true)

            let expectedPopcount: Index<Bit>.Count = 246
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `clear.range multi word`() throws {
            var bits = Bit.Vector.Static<4>()
            bits.set.all()

            let lower: Index<Bit> = 60
            let upper: Index<Bit> = 130
            try bits.clear.range(lower..<upper)

            #expect(bits[59] == true)
            #expect(bits[60] == false)
            #expect(bits[100] == false)
            #expect(bits[129] == false)
            #expect(bits[130] == true)

            let expectedPopcount: Index<Bit>.Count = 186
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `set.range then clear.range roundtrip`() throws {
            var bits = Bit.Vector.Static<4>()
            let lower: Index<Bit> = 0
            let upper: Index<Bit> = 100
            try bits.set.range(lower..<upper)

            let expectedPopcount: Index<Bit>.Count = 100
            #expect(bits.popcount == expectedPopcount)

            try bits.clear.range(lower..<upper)
            #expect(bits.isEmpty == true)
        }

        @Test
        func `set.range single bit`() throws {
            var bits = Bit.Vector.Static<4>()
            let lower: Index<Bit> = 42
            let upper: Index<Bit> = 43
            try bits.set.range(lower..<upper)

            #expect(bits[41] == false)
            #expect(bits[42] == true)
            #expect(bits[43] == false)

            let expectedPopcount: Index<Bit>.Count = 1
            #expect(bits.popcount == expectedPopcount)
        }

        @Test
        func `set.range preserves existing bits`() throws {
            var bits = Bit.Vector.Static<4>()
            bits[0] = true
            bits[200] = true

            let lower: Index<Bit> = 10
            let upper: Index<Bit> = 20
            try bits.set.range(lower..<upper)

            #expect(bits[0] == true)
            #expect(bits[200] == true)

            let expectedPopcount: Index<Bit>.Count = 12
            #expect(bits.popcount == expectedPopcount)
        }
    }

    extension `Bit.Vector.Static Tests` {
        @Test
        func `Toggle flips one bit of a vector`() {
            let vector = Bit.Vector(capacity: 8)
            vector[5].toggle()
            #expect(vector[5])
            vector[5].toggle()
            #expect(!vector[5])
        }

        @Test
        func `Views visit positions through every iteration form`() throws {
            let vector = Bit.Vector(capacity: 3)
            vector[1] = true

            var visited: [Index<Bit>] = []
            vector.ones.forEach { visited.append($0) }
            #expect(visited == [1])

            var ones: Bit.Vector.Ones.View = vector.ones.makeIterator()
            #expect(ones.next() == 1)

            visited = []
            vector.zeros.forEach { visited.append($0) }
            #expect(visited == [0, 2])

            var zeros: Bit.Vector.Zeros.View = vector.zeros.makeIterator()
            #expect(zeros.next() == 0)

            let view = vector.zeros
            var chunked = view.iterableMakeIterator()
            let span = chunked.next(maximumCount: Cardinal.one)
            #expect(span.count == 1)
            let position = span[0]
            #expect(position == 0)

            let bounded = try Bit.Vector.Bounded(capacity: 3, [false, true])
            let set = bounded.ones
            var indices = set.iterableMakeIterator()
            let first = indices.next(maximumCount: Cardinal.one)
            #expect(first.count == 1)
            let found = first[0]
            #expect(found == 1)
        }
    }

    extension `Bit.Vector.Static Tests` {
        @Test
        func `Static reports full after every bit is toggled on`() {
            var bits = Bit.Vector.Static<1>()
            #expect(!bits.isFull)
            for position in 0..<UInt(UInt.bitWidth) {
                bits[Index<Bit>(_unchecked: Ordinal(position))].toggle()
            }
            #expect(bits.isFull)
        }
    }
#endif
