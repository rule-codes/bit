#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let indicesMaximum: Index<Bit>.Count = 100

        @Test
        func `__BitVectorIndices.iterableMakeIterator() by hand`() {
            let ones = Self.bounded().ones
            Self.record("__BitVectorIndices.iterableMakeIterator()", expected: 0) {
                let iterator = ones.iterableMakeIterator()
                _ = iterator
            }
        }

        @Test
        func `__BitVectorIndices.bit by hand`() {
            let ones = Self.bounded().ones
            Self.record("__BitVectorIndices.bit", expected: 0) { Benchmark.consume(ones.bit) }
        }

        @Test
        func `__BitVectorIndices.first(maximum:) by hand`() {
            let ones = Self.bounded().ones
            Self.record("__BitVectorIndices.first(maximum:)", expected: 0) {
                Benchmark.consume(ones.first(maximum: Self.indicesMaximum))
            }
        }

        @Test
        func `__BitVectorIndices.next() by hand`() {
            var ones = Self.bounded().ones
            Self.record("__BitVectorIndices.next()", expected: 0) { Benchmark.consume(ones.next()) }
        }

        @Test
        func `__BitVectorIndices.makeIterator() by hand`() {
            let ones = Self.bounded().ones
            Self.record("__BitVectorIndices.makeIterator()", expected: 0) {
                var iterator: Bit.Vector.Ones.Bounded = ones.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__BitVectorIterator.next() by hand`() {
            var iterator = Self.bounded().makeIterator()
            Self.record("__BitVectorIterator.next()", expected: 0) { Benchmark.consume(iterator.next()) }
        }
    }
#endif
