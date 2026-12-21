#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let vectorCapacity: Index<Bit>.Count = 130
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let vectorIndex: Index<Bit> = 67

        static func vector() -> Bit.Vector {
            let vector = Bit.Vector(capacity: Self.vectorCapacity)
            vector[3] = true
            vector[67] = true
            return vector
        }

        @Test
        func `Bit.Vector.init(capacity:) allocates its words`() {
            Self.record("Bit.Vector.init(capacity:)", expected: 1) {
                let vector = Bit.Vector(capacity: Self.vectorCapacity)
                Benchmark.consume(vector.capacity)
            }
        }

        @Test
        func `Bit.Vector.subscript(_:) by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.subscript(_:)", expected: 0) { Benchmark.consume(vector[Self.vectorIndex]) }
        }

        @Test
        func `Bit.Vector.subscript(word:) by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.subscript(word:)", expected: 0) { Benchmark.consume(vector[word: 1]) }
        }

        @Test
        func `Bit.Vector.count by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.count", expected: 0) { Benchmark.consume(vector.count) }
        }

        @Test
        func `Bit.Vector.isEmpty by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.isEmpty", expected: 0) { Benchmark.consume(vector.isEmpty) }
        }

        @Test
        func `Bit.Vector.isFull by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.isFull", expected: 0) { Benchmark.consume(vector.isFull) }
        }

        @Test
        func `Bit.Vector.words by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.words", expected: 0) { Benchmark.consume(vector.words.count) }
        }

        @Test
        func `Bit.Vector.mutableWords by hand`() {
            var vector = Self.vector()
            Self.record("Bit.Vector.mutableWords", expected: 0) { Benchmark.consume(vector.mutableWords.count) }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.ones by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.ones", expected: 0) {
                var ones = vector.ones
                Benchmark.consume(ones.next())
            }
        }

        @Test
        func `Bit.Vector.zeros by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.zeros", expected: 0) {
                var zeros = vector.zeros
                Benchmark.consume(zeros.next())
            }
        }

        @Test
        func `Bit.Vector.take() allocates the empty vector it leaves`() {
            var vector = Self.vector()
            Self.record("Bit.Vector.take()", expected: 1) {
                let taken = vector.take()
                Benchmark.consume(taken.count)
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.toggle(_:) by hand`() {
            let vector = Self.vector()
            Self.record("Bit.Vector.toggle(_:)", expected: 0) { vector.toggle(Self.vectorIndex) }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Ones.View.next() by hand`() {
            let vector = Self.vector()
            var ones = vector.ones
            Self.record("Bit.Vector.Ones.View.next()", expected: 0) { Benchmark.consume(ones.next()) }
        }

        @Test
        func `Bit.Vector.Ones.View.makeIterator() by hand`() {
            let vector = Self.vector()
            let ones = vector.ones
            Self.record("Bit.Vector.Ones.View.makeIterator()", expected: 0) {
                var iterator: Bit.Vector.Ones.View = ones.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Bit.Vector.Ones.View.iterableMakeIterator() by hand`() {
            let vector = Self.vector()
            let ones = vector.ones
            Self.record("Bit.Vector.Ones.View.iterableMakeIterator()", expected: 0) {
                let iterator = ones.iterableMakeIterator()
                _ = iterator
            }
        }

        @Test
        func `Bit.Vector.Ones.View.forEach(_:) by hand`() {
            let vector = Self.vector()
            let ones = vector.ones
            Self.record("Bit.Vector.Ones.View.forEach(_:)", expected: 0) { ones.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Bit.Vector.Zeros.View.next() by hand`() {
            let vector = Self.vector()
            var zeros = vector.zeros
            Self.record("Bit.Vector.Zeros.View.next()", expected: 0) { Benchmark.consume(zeros.next()) }
        }

        @Test
        func `Bit.Vector.Zeros.View.makeIterator() by hand`() {
            let vector = Self.vector()
            let zeros = vector.zeros
            Self.record("Bit.Vector.Zeros.View.makeIterator()", expected: 0) {
                var iterator: Bit.Vector.Zeros.View = zeros.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Bit.Vector.Zeros.View.iterableMakeIterator() by hand`() {
            let vector = Self.vector()
            let zeros = vector.zeros
            Self.record("Bit.Vector.Zeros.View.iterableMakeIterator()", expected: 0) {
                let iterator = zeros.iterableMakeIterator()
                _ = iterator
            }
        }

        @Test
        func `Bit.Vector.Zeros.View.forEach(_:) by hand`() {
            let vector = Self.vector()
            let zeros = vector.zeros
            Self.record("Bit.Vector.Zeros.View.forEach(_:)", expected: 0) { zeros.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Property.Inout.first() by hand`() {
            var vector = Self.vector()
            Self.record("Property.Inout.first()", expected: 0) { Benchmark.consume(vector.pop.first()) }
        }

        @Test
        func `_BitVectorProtocol.pop by hand`() {
            var vector = Self.vector()
            Self.record("_BitVectorProtocol.pop", expected: 0) { Benchmark.consume(vector.pop.first()) }
        }

        @Test
        func `Property.Inout.range(_:) to set by hand`() {
            var vector = Self.vector()
            Self.record("Property.Inout.range(_: Swift::Range<Index<Bit>>)", expected: 0) { vector.set.range(5..<100) }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Property.Inout.range(_:) to clear by hand`() {
            var vector = Self.vector()
            Self.record("Property.Inout.range(_: Swift::Range<Index<Bit>>)", expected: 0) {
                vector.clear.range(5..<100)
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Property.Inout.all() to set by hand`() {
            var vector = Self.vector()
            Self.record("Property.Inout.all()", expected: 0) { vector.set.all() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Property.Inout.all() to clear by hand`() {
            var vector = Self.vector()
            Self.record("Property.Inout.all()", expected: 0) { vector.clear.all() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorProtocol.set by hand`() {
            var vector = Self.vector()
            Self.record("_BitVectorProtocol.`set`", expected: 0) { vector.set.all() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorProtocol.clear by hand`() {
            var vector = Self.vector()
            Self.record("_BitVectorProtocol.clear", expected: 0) { vector.clear.all() }
            Benchmark.consume(vector.count)
        }
    }
#endif
