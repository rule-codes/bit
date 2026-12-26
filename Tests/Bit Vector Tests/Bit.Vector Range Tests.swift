#if Vector
    import Testing

    import Bit_Vector

    @Suite
    struct `Bit.Vector Range Tests` {

        struct Generator: RandomNumberGenerator {
            var state: UInt64

            mutating func next() -> UInt64 {
                state &+= 0x9E37_79B9_7F4A_7C15
                var value = state
                value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
                value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
                return value ^ (value >> 31)
            }
        }

        static let lengths = [0, 1, 63, 64, 65, 127, 128, 129, 300]

        static func index(_ position: Int) -> Index<Bit> {
            Index<Bit>.Count(Cardinal(UInt(position))).map(Ordinal.init)
        }

        @Test(arguments: lengths)
        func `fill and toggle of a range change the bits of the range only`(_ length: Int) throws {
            var generator = Generator(state: UInt64(length))
            var model = (0..<length).map { _ in Bool.random(using: &generator) }
            var vector = Bit.Vector.Dynamic(model)
            for _ in 0..<200 {
                let lower = Int.random(in: 0...length, using: &generator)
                let upper = Int.random(in: lower...length, using: &generator)
                let range = Self.index(lower)..<Self.index(upper)
                switch Int.random(in: 0..<3, using: &generator) {
                case 0:
                    try vector.fill(range, with: .one)
                    for position in lower..<upper { model[position] = true }

                case 1:
                    try vector.fill(range, with: .zero)
                    for position in lower..<upper { model[position] = false }

                default:
                    try vector.toggle(range)
                    for position in lower..<upper { model[position].toggle() }
                }
                #expect(Array(vector) == model)
                #expect(vector == Bit.Vector.Dynamic(model))
            }
        }

        @Test(arguments: lengths)
        func `a range that ends after the count is refused`(_ length: Int) {
            var vector = Bit.Vector.Dynamic(count: Index<Bit>.Count(Cardinal(UInt(length))))
            let range = Self.index(0)..<Self.index(length + 1)
            #expect(throws: Bit.Vector.Dynamic.Error.self) { try vector.fill(range, with: .one) }
            #expect(throws: Bit.Vector.Dynamic.Error.self) { try vector.toggle(range) }
        }

        @Test(arguments: lengths)
        func `words give back the bits and drop those beyond the count`(_ length: Int) {
            var generator = Generator(state: UInt64(length &+ 3))
            let words = (0..<6).map { _ in generator.next() as UInt64 }.map { UInt(truncatingIfNeeded: $0) }
            let count = Index<Bit>.Count(Cardinal(UInt(length)))
            let vector = Bit.Vector.Dynamic(words: words, count: count)
            let expected = (0..<length).map { words[$0 / UInt.bitWidth] & (1 << ($0 % UInt.bitWidth)) != 0 }
            #expect(vector == Bit.Vector.Dynamic(expected))
            #expect(Bit.Vector.Dynamic(words: vector.words, count: count) == vector)
        }

        @Test(arguments: lengths, lengths)
        func `appending a run after a removal sets exactly its bits`(_ kept: Int, _ added: Int) throws {
            let size = { (length: Int) in Index<Bit>.Count(Cardinal(UInt(length))) }
            for bit in [Bit.zero, Bit.one] {
                var vector = Bit.Vector.Dynamic(repeating: .one, count: size(kept + 130))
                try vector.remove(Self.index(kept)..<Self.index(kept + 130))
                try vector.insert(repeating: bit, count: size(added), at: Self.index(kept))
                let model =
                    Array(repeating: true, count: kept) + Array(repeating: bit == .one, count: added)
                #expect(Array(vector) == model)
                #expect(vector == Bit.Vector.Dynamic(model))

                var bounded = Bit.Vector.Bounded(capacity: size(kept + added + 130))
                try bounded.insert(repeating: .one, count: size(kept + 130), at: Self.index(0))
                try bounded.remove(Self.index(kept)..<Self.index(kept + 130))
                try bounded.insert(repeating: bit, count: size(added), at: Self.index(kept))
                #expect(Array(bounded) == model)
            }
        }

        @Test
        func `reserving room keeps the bits`() {
            var vector = Bit.Vector.Dynamic([true, false, true])
            vector.reserve(minimum: Index<Bit>.Count(Cardinal(UInt(1000))))
            #expect(vector.capacity >= Index<Bit>.Count(Cardinal(UInt(1000))))
            #expect(Array(vector) == [true, false, true])
        }
    }
#endif
