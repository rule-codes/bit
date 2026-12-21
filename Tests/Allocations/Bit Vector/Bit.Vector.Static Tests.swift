#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let staticIndex: Index<Bit> = 67

        static func staticVector() -> Bit.Vector.Static<2> {
            var vector = Bit.Vector.Static<2>()
            vector[3] = true
            vector[67] = true
            return vector
        }

        @Test
        func `Bit.Vector.Static.init() by hand`() {
            Self.record("Bit.Vector.Static.init()", expected: 0) { Benchmark.consume(Bit.Vector.Static<2>()) }
        }

        @Test
        func `Bit.Vector.Static.capacity by hand`() {
            Self.record("Bit.Vector.Static.capacity", expected: 0) { Benchmark.consume(Bit.Vector.Static<2>.capacity) }
        }

        @Test
        func `Bit.Vector.Static.subscript(word:) by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.subscript(word:)", expected: 0) { Benchmark.consume(vector[word: 1]) }
        }

        @Test
        func `Bit.Vector.Static.subscript(_:) by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.subscript(_:)", expected: 0) { Benchmark.consume(vector[Self.staticIndex]) }
        }

        @Test
        func `Bit.Vector.Static.count by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.count", expected: 0) { Benchmark.consume(vector.count) }
        }

        @Test
        func `Bit.Vector.Static.isEmpty by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.isEmpty", expected: 0) { Benchmark.consume(vector.isEmpty) }
        }

        @Test
        func `Bit.Vector.Static.isFull by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.isFull", expected: 0) { Benchmark.consume(vector.isFull) }
        }

        @Test
        func `Bit.Vector.Static.toggle(_:) by hand`() {
            var vector = Self.staticVector()
            Self.record("Bit.Vector.Static.toggle(_:)", expected: 0) { vector.toggle(Self.staticIndex) }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Static.ones by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.ones", expected: 0) {
                var ones = vector.ones
                Benchmark.consume(ones.next())
            }
        }

        @Test
        func `Bit.Vector.Static.zeros by hand`() {
            let vector = Self.staticVector()
            Self.record("Bit.Vector.Static.zeros", expected: 0) {
                var zeros = vector.zeros
                Benchmark.consume(zeros.next())
            }
        }
    }
#endif
