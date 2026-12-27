#if Vector
    import Bit_Vector
    import Cardinal
    import Index
    import Ordinal
    import Tagged
    import Testing

    private let lengths = [0, 1, 2, 63, 64, 65, 127, 128, 129, 191, 192]

    private struct Seeded {
        var state: UInt64

        mutating func next(below bound: Int) -> Int {
            state &+= 0x9E37_79B9_7F4A_7C15
            var mixed = state
            mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
            mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
            return Int((mixed ^ (mixed >> 31)) % UInt64(bound))
        }

        mutating func bools(_ count: Int) -> [Bool] {
            (0..<count).map { _ in next(below: 2) == 1 }
        }
    }

    private func count(_ value: Int) -> Index<Bit>.Count {
        Index<Bit>.Count(_unchecked: Cardinal(UInt(value)))
    }

    private func index(_ value: Int) -> Index<Bit> {
        Index<Bit>(_unchecked: Ordinal(UInt(value)))
    }

    private func bits(of vector: some Bit.Vector.`Protocol`) -> [Bool] {
        let length = Int(bitPattern: vector.count)
        var result: [Bool] = []
        for offset in 0..<((length + UInt.bitWidth - 1) / UInt.bitWidth) {
            let word = vector[word: Index<UInt>(_unchecked: Ordinal(UInt(offset)))]
            for bit in 0..<UInt.bitWidth {
                let value = (word >> bit) & 1 == 1
                if offset * UInt.bitWidth + bit < length {
                    result.append(value)
                } else {
                    #expect(!value, "an unused bit is set")
                }
            }
        }
        return result
    }

    private func dynamic(_ bools: [Bool]) -> Bit.Vector.Dynamic {
        Bit.Vector.Dynamic(bools)
    }

    private func bounded(_ bools: [Bool]) throws -> Bit.Vector.Bounded {
        try Bit.Vector.Bounded(capacity: 200, bools)
    }

    private func inline(_ bools: [Bool]) throws -> Bit.Vector.Inline<4> {
        var vector = Bit.Vector.Inline<4>()
        for value in bools {
            try vector.append(value ? .one : .zero)
        }
        return vector
    }

    private func `static`(_ bools: [Bool]) -> Bit.Vector.Static<3> {
        var vector = Bit.Vector.Static<3>()
        for (offset, value) in bools.enumerated() {
            vector[index(offset)] = value
        }
        return vector
    }

    private func expectLaws<Vector: Bit.Vector.Value>(
        _ a: Vector,
        _ b: Vector,
        shift: Int
    ) throws {
        let x = bits(of: a)
        let y = bits(of: b)

        #expect(bits(of: try a & b) == zip(x, y).map { $0 && $1 })
        #expect(bits(of: try a | b) == zip(x, y).map { $0 || $1 })
        #expect(bits(of: try a ^ b) == zip(x, y).map { $0 != $1 })
        #expect(bits(of: ~a) == x.map { !$0 })

        var inPlace = a
        try inPlace &= b
        #expect(bits(of: inPlace) == zip(x, y).map { $0 && $1 })
        inPlace = a
        try inPlace |= b
        #expect(bits(of: inPlace) == zip(x, y).map { $0 || $1 })
        inPlace = a
        try inPlace ^= b
        #expect(bits(of: inPlace) == zip(x, y).map { $0 != $1 })
        inPlace = a
        inPlace.toggle()
        #expect(bits(of: inPlace) == x.map { !$0 })

        #expect(bits(of: ~(~a)) == x)
        #expect(bits(of: ~(try a & b)) == bits(of: try ~a | ~b))
        #expect(bits(of: ~(try a | b)) == bits(of: try ~a & ~b))

        let kept = Swift.max(x.count - shift, 0)
        let zeros = [Bool](repeating: false, count: x.count - kept)
        #expect(bits(of: a << count(shift)) == zeros + x.prefix(kept))
        #expect(bits(of: a >> count(shift)) == x.suffix(kept) + zeros)
    }

    private func expectEdits<Vector: Bit.Vector.Resizable>(
        _ start: Vector,
        limit: Int,
        random: inout Seeded
    ) throws {
        var vector = start
        var model = bits(of: start)
        for _ in 0..<40 {
            let room = limit - model.count
            let at = random.next(below: model.count + 1)
            switch random.next(below: 5) {
            case 0 where room > 0:
                let bit = random.next(below: 2) == 1
                try vector.insert(bit ? .one : .zero, at: index(at))
                model.insert(bit, at: at)

            case 1:
                let length = random.next(below: Swift.min(room, 130) + 1)
                let bit = random.next(below: 2) == 1
                try vector.insert(repeating: bit ? .one : .zero, count: count(length), at: index(at))
                model.insert(contentsOf: repeatElement(bit, count: length), at: at)

            case 2:
                let inserted = random.bools(random.next(below: Swift.min(room, 130) + 1))
                try vector.insert(contentsOf: dynamic(inserted), at: index(at))
                model.insert(contentsOf: inserted, at: at)

            case 3 where at < model.count:
                let removed = try vector.remove(at: index(at))
                #expect(removed == model.remove(at: at))

            default:
                let end = at + random.next(below: model.count - at + 1)
                try vector.remove(index(at)..<index(end))
                model.removeSubrange(at..<end)
            }
            #expect(bits(of: vector) == model)
        }
    }

    @Suite struct `_BitVectorValue Tests` {
        @Test(arguments: lengths)
        func `Every operation agrees with an array of Bool, on each form`(length: Int) throws {
            var random = Seeded(state: UInt64(length) &+ 1)
            for _ in 0..<8 {
                let x = random.bools(length)
                let y = random.bools(length)
                for shift in [0, 1, 63, 64, 65, random.next(below: length + 1), length, length + 70] {
                    try expectLaws(dynamic(x), dynamic(y), shift: shift)
                    try expectLaws(try bounded(x), try bounded(y), shift: shift)
                    try expectLaws(try inline(x), try inline(y), shift: shift)
                }
            }
        }

        @Test
        func `A fixed vector agrees with an array of Bool`() throws {
            var random = Seeded(state: 7)
            for shift in [0, 1, 63, 64, 65, 128, 191, 192, 300] {
                try expectLaws(`static`(random.bools(192)), `static`(random.bools(192)), shift: shift)
            }
        }

        @Test
        func `A shift by the largest count clears the vector`() {
            let vector = dynamic([true, true, true])
            #expect(bits(of: vector << count(Int.max)) == [false, false, false])
            #expect(bits(of: vector >> count(Int.max)) == [false, false, false])
        }

        @Test(arguments: lengths)
        func `Insert and remove agree with an array of Bool`(length: Int) throws {
            var random = Seeded(state: UInt64(length) &+ 100)
            for _ in 0..<4 {
                let x = random.bools(length)
                try expectEdits(dynamic(x), limit: 600, random: &random)
                try expectEdits(try bounded(x), limit: 200, random: &random)
                try expectEdits(try inline(x), limit: 256, random: &random)
            }
        }

        @Test
        func `Words left over from popLast do not return as bits`() throws {
            var vector = Bit.Vector.Dynamic(repeating: .one, count: 130)
            while vector.count > 1 { vector.removeLast() }
            try vector.insert(repeating: .zero, count: 129, at: index(1))
            #expect(bits(of: vector) == [true] + [Bool](repeating: false, count: 129))
        }

        @Test
        func `A vector goes into itself`() throws {
            var vector = dynamic([true, false, true])
            try vector.insert(contentsOf: vector, at: index(1))
            #expect(bits(of: vector) == [true, true, false, true, false, true])
        }

        @Test
        func `Two counts that differ are refused and both vectors stay`() {
            var left = dynamic([true, false])
            let right = dynamic([true])
            #expect(throws: Bit.Vector.Dynamic.Error.mismatch(left: 2, right: 1)) {
                try left |= right
            }
            #expect(throws: Bit.Vector.Dynamic.Error.mismatch(left: 2, right: 1)) {
                _ = try left & right
            }
            #expect(bits(of: left) == [true, false])
        }

        @Test
        func `An index past the count and a full vector are refused and nothing changes`() throws {
            var vector = try Bit.Vector.Bounded(capacity: 2, [true, false])
            #expect(throws: Bit.Vector.Bounded.Error.overflow) { try vector.insert(.one, at: index(0)) }
            #expect(throws: Bit.Vector.Bounded.Error.bounds(index: 3, count: 2)) {
                try vector.insert(.one, at: index(3))
            }
            #expect(throws: Bit.Vector.Bounded.Error.bounds(index: 2, count: 2)) {
                _ = try vector.remove(at: index(2))
            }
            #expect(throws: Bit.Vector.Bounded.Error.bounds(index: 3, count: 2)) {
                try vector.remove(index(0)..<index(3))
            }
            #expect(bits(of: vector) == [true, false])
        }

        private func expectOverflow<Vector: Bit.Vector.Resizable>(
            _ start: Vector,
            _ error: Vector.Failure
        ) where Vector.Failure: Equatable {
            var vector = start
            for at in [0, 2] {
                #expect(throws: error) {
                    try vector.insert(repeating: .one, count: Index<Bit>.Count(.max), at: index(at))
                }
            }
            #expect(bits(of: vector) == bits(of: start))
        }

        @Test
        func `A length that takes the count past the largest is refused and nothing changes`() throws {
            expectOverflow(dynamic([true, false]), .overflow)
            expectOverflow(try bounded([true, false]), .overflow)
            expectOverflow(try inline([true, false]), .overflow)
        }
    }
#endif
