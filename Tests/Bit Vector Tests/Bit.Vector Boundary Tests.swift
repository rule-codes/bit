#if Vector
    import Bit_Vector
    import Cardinal
    import Index
    import Ordinal
    import Tagged
    import Testing

    private func size(_ value: Int) -> Index<Bit>.Count {
        Index<Bit>.Count(Cardinal(UInt(value)))
    }

    private func index(_ value: Int) -> Index<Bit> {
        size(value).map(Ordinal.init)
    }

    private func expectBounds<Vector: Bit.Vector.Resizable>(_ vector: Vector) throws
    where Vector.Failure: Equatable {
        var vector = vector
        let count = Int(clamping: vector.count)
        let past = Vector._bounds(index: index(count), count: size(count))
        #expect(throws: past) { try vector.get(index(count)) }
        #expect(throws: past) { try vector.set(index(count)) }
        #expect(throws: past) { try vector.clear(index(count)) }
        #expect(throws: past) { try vector.toggle(index(count)) }
        #expect(throws: past) { try vector.remove(at: index(count)) }
        try vector.set(index(count - 1))
        #expect(try vector.get(index(count - 1)))
        #expect(vector.last == true)
        try vector.toggle(index(count - 1))
        #expect(vector.last == false)
        vector[index(count - 1)] = true
        #expect(vector.popcount == 1)
        vector[index(count - 1)] = false
        #expect(vector.popcount == .zero)
    }

    private typealias Fewer = Bit.Vector.Static<
        -1
    >

    @Suite struct `Bit.Vector Boundary Tests` {

        @Test(arguments: [1, 63, 64, 65, 128])
        func `the last bit can be read and written and the next one is refused`(_ count: Int) throws {
            try expectBounds(Bit.Vector.Dynamic(count: size(count)))
            try expectBounds(try Bit.Vector.Bounded(capacity: size(count + 70), count: size(count)))
            try expectBounds(try Bit.Vector.Inline<3>(count: size(count)))
        }

        @Test
        func `a subscript traps at the count of a dynamic vector`() async {
            await #expect(processExitsWith: .failure) { _ = Bit.Vector.Dynamic(count: 8)[8] }
            await #expect(processExitsWith: .failure) {
                var bits = Bit.Vector.Dynamic(count: 8)
                bits[8] = true
            }
        }

        @Test
        func `a subscript traps at the capacity of a fixed vector`() async {
            await #expect(processExitsWith: .failure) { _ = Bit.Vector.Static<1>()[64] }
            await #expect(processExitsWith: .failure) {
                var bits = Bit.Vector.Static<1>()
                bits[64] = true
            }
        }

        @Test
        func `a word read traps past the last word of each form`() async {
            await #expect(processExitsWith: .failure) { _ = Bit.Vector(capacity: 64)[word: 1] }
            await #expect(processExitsWith: .failure) { _ = Bit.Vector.Dynamic(count: 64)[word: 1] }
            await #expect(processExitsWith: .failure) { _ = Bit.Vector.Bounded(count: 64)[word: 1] }
            await #expect(processExitsWith: .failure) { _ = Bit.Vector.Inline<1>()[word: 1] }
            await #expect(processExitsWith: .failure) { _ = Bit.Vector.Static<1>()[word: 1] }
        }

        @Test
        func `a word write traps past the last word of each form`() async {
            await #expect(processExitsWith: .failure) { Bit.Vector(capacity: 64)[word: 1] = 1 }
            await #expect(processExitsWith: .failure) {
                var bits = Bit.Vector.Dynamic(count: 64)
                bits[word: 1] = 1
            }
            await #expect(processExitsWith: .failure) {
                var bits = Bit.Vector.Bounded(count: 64)
                bits[word: 1] = 1
            }
            await #expect(processExitsWith: .failure) {
                var bits = Bit.Vector.Inline<1>()
                bits[word: 1] = 1
            }
            await #expect(processExitsWith: .failure) {
                var bits = Bit.Vector.Static<1>()
                bits[word: 1] = 1
            }
        }

        @Test
        func `a word position past the largest Int traps`() async {
            await #expect(processExitsWith: .failure) {
                _ = Bit.Vector(capacity: 64)[word: Index<UInt>(_unchecked: Ordinal(.max))]
            }
        }

        @Test
        func `a vector of no bits holds, visits and pops nothing`() {
            var bits = Bit.Vector(capacity: .zero)
            var ones = bits.ones
            #expect(ones.next() == nil)
            var zeros = bits.zeros
            #expect(zeros.next() == nil)
            #expect(bits.isFull == true)
            #expect(bits.pop.first() == nil)
            bits.set.all()
            #expect(bits.popcount == .zero)
        }

        @Test
        func `zeros of a full vector end after its last word`() {
            var bits = Bit.Vector(capacity: 130)
            bits.set.all()
            var zeros = bits.zeros
            #expect(zeros.next() == nil)
            bits[129] = false
            var last = bits.zeros
            #expect(last.next() == 129)
            #expect(last.next() == nil)
        }

        @Test
        func `a set bit past the capacity is not visited and not popped`() {
            var bits = Bit.Vector(capacity: 3)
            bits[word: 0] = 0b1_1010
            var ones = bits.ones
            #expect(ones.next() == 1)
            #expect(ones.next() == nil)
            #expect(bits.pop.first() == 1)
            #expect(bits.pop.first() == nil)
        }

        @Test
        func `a range may end at the count and an empty range changes nothing`() throws {
            var bits = Bit.Vector(capacity: 70)
            try bits.set.range(60..<70)
            #expect(bits.popcount == 10)
            try bits.clear.range(65..<70)
            #expect(bits.popcount == 5)
            try bits.set.range(9..<9)
            try bits.clear.range(60..<60)
            try bits.set.range(90..<90)
            #expect(bits.popcount == 5)
        }

        @Test
        func `a fixed form takes exactly its capacity`() throws {
            #expect(try Bit.Vector.Inline<1>(count: 64).isFull)
            #expect(try Bit.Vector.Inline<1>(repeating: .one, count: 64).popcount == 64)
            #expect(throws: Bit.Vector.Inline<1>.Error.overflow) { try Bit.Vector.Inline<1>(count: 65) }
            #expect(throws: Bit.Vector.Inline<1>.Error.overflow) {
                try Bit.Vector.Inline<1>(repeating: .one, count: 65)
            }
            #expect(throws: Bit.Vector.Bounded.Error.overflow) {
                try Bit.Vector.Bounded(capacity: 2, repeating: .one, count: 3)
            }
            var bits = try Bit.Vector.Inline<1>(count: 64)
            #expect(throws: Bit.Vector.Inline<1>.Error.overflow) { try bits.insert(.one, at: 64) }
            #expect(bits.count == 64)
        }

        @Test
        func `a form of no words or fewer holds nothing`() {
            #expect(Bit.Vector.Static<0>.capacity == .zero)
            #expect(Fewer.capacity == .zero)
            #expect(Bit.Vector.Inline<0>().isFull)
            #expect(Array(Bit.Vector.Static<0>().ones).isEmpty)
            #expect(Bit.Vector.Static<0>().zeros.first(maximum: 8) == nil)
        }

        @Test
        func `two counts that differ are refused by each operation of each form`() throws {
            let short = try Bit.Vector.Bounded(capacity: 8, [true])
            var long = try Bit.Vector.Bounded(capacity: 8, [true, false])
            let bounded = Bit.Vector.Bounded.Error.mismatch(left: 2, right: 1)
            #expect(throws: bounded) { try long &= short }
            #expect(throws: bounded) { try long |= short }
            #expect(throws: bounded) { try long ^= short }
            #expect(long == (try Bit.Vector.Bounded(capacity: 8, [true, false])))
            #expect(throws: Bit.Vector.Inline<1>.Error.mismatch(left: 2, right: 1)) {
                try Bit.Vector.Inline<1>(count: 2) & Bit.Vector.Inline<1>(count: 1)
            }
        }

        @Test
        func `an empty vector is all true and all false`() {
            #expect(Bit.Vector.Bounded(capacity: 8).all.true)
            #expect(Bit.Vector.Bounded(capacity: 8).all.false)
            #expect(Bit.Vector.Dynamic().all.true)
            var inline = Bit.Vector.Inline<1>()
            let isTrue = inline.all.true
            #expect(isTrue)
        }

        @Test
        func `vectors of one count differ by a bit and hash apart`() throws {
            let bits = [Bool](repeating: false, count: 100)
            var other = bits
            other[70] = true
            #expect(try Bit.Vector.Bounded(capacity: 100, bits) != Bit.Vector.Bounded(capacity: 100, other))
            #expect(Bit.Vector.Dynamic(bits) != Bit.Vector.Dynamic(other))
            #expect(Bit.Vector.Dynamic(bits).hashValue != Bit.Vector.Dynamic(other).hashValue)
            var inline = try Bit.Vector.Inline<2>(count: 100)
            let empty = inline
            inline[70] = true
            #expect(inline != empty)
        }

        @Test
        func `a description shows the first 64 bits`() throws {
            let shown = "1" + String(repeating: "0", count: 63)
            for (count, rest) in [(64, ""), (65, "...")] {
                var bits = Bit.Vector.Dynamic(count: size(count))
                bits[0] = true
                #expect(bits.description == "Bit.Vector.Dynamic(\(shown)\(rest))")
                var bounded = try Bit.Vector.Bounded(capacity: 90, count: size(count))
                bounded[0] = true
                #expect(bounded.description == "Bit.Vector.Bounded(\(shown)\(rest), capacity: 90)")
                var inline = try Bit.Vector.Inline<2>(count: size(count))
                inline[0] = true
                #expect(inline.description == "Bit.Vector.Inline<2>(\(shown)\(rest))")
            }
        }

        @Test
        func `words that run out leave the rest of the bits clear`() {
            let bits = Bit.Vector.Dynamic(words: [~0], count: 130)
            #expect(bits.popcount == 64)
            #expect(Array(bits.words) == [~0, 0, 0])
        }

        @Test
        func `removing all bits keeps or releases the storage as asked`() {
            var kept = Bit.Vector.Dynamic(count: 1000)
            kept.removeAll(capacity: .kept)
            #expect(kept.capacity >= 1000)
            var released = Bit.Vector.Dynamic(count: 1000)
            released.removeAll()
            #expect(released.capacity == .zero)
        }

        @Test
        func `a bit that was taken off does not come back with the next one`() throws {
            var bits = Bit.Vector.Dynamic([true])
            bits.popLast()
            bits.append(.zero)
            #expect(bits.popcount == .zero)
            var bounded = try Bit.Vector.Bounded(capacity: 8, repeating: .one, count: 8)
            bounded.removeAll()
            try bounded.append(.zero)
            #expect(bounded.popcount == .zero)
            var inline = try Bit.Vector.Inline<1>(repeating: .one, count: 64)
            inline.removeAll()
            try inline.append(.zero)
            #expect(inline.popcount == .zero)
        }

        @Test
        func `shrinking drops whole words and the bits do not come back`() {
            var bits = Bit.Vector.Dynamic(repeating: .one, count: 200)
            bits.resize(to: 65)
            #expect(bits.words.count == 2)
            bits.resize(to: 200)
            #expect(bits.popcount == 65)
        }

        @Test
        func `a run of ones after popLast fills the word that was left over`() throws {
            var bits = Bit.Vector.Dynamic(repeating: .zero, count: 65)
            bits.popLast()
            try bits.insert(repeating: .one, count: 64, at: 64)
            #expect(bits.count == 128)
            #expect(bits.popcount == 64)
            #expect(bits[127])
        }
    }
#endif
