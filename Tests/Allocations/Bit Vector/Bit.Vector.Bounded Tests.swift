#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let boundedCapacity: Index<Bit>.Count = 200
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let boundedCount: Index<Bit>.Count = 130
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let boundedIndex: Index<Bit> = 67
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let boundedElements: [Bool] = [true, false, true]

        static func bounded() -> Bit.Vector.Bounded {
            do {
                var vector = try Bit.Vector.Bounded(capacity: Self.boundedCapacity, count: Self.boundedCount)
                try vector.set(3)
                try vector.set(67)
                return vector
            } catch {
                preconditionFailure("The count is within the capacity")
            }
        }

        @Test
        func `Bit.Vector.Bounded.init(capacity:) allocates its words`() {
            Self.record("Bit.Vector.Bounded.init(capacity:)", expected: 1) {
                Benchmark.consume(Bit.Vector.Bounded(capacity: Self.boundedCapacity))
            }
        }

        @Test
        func `Bit.Vector.Bounded.init(capacity:count:) allocates its words`() {
            Self.record("Bit.Vector.Bounded.init(capacity:count:)", expected: 1) {
                do { Benchmark.consume(try Bit.Vector.Bounded(capacity: Self.boundedCapacity, count: Self.boundedCount)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Bounded.init(count:) allocates its words`() {
            Self.record("Bit.Vector.Bounded.init(count:)", expected: 1) {
                Benchmark.consume(Bit.Vector.Bounded(count: Self.boundedCount))
            }
        }

        @Test
        func `Bit.Vector.Bounded.init(capacity:_:) allocates its words`() {
            let elements = Self.boundedElements
            Self.record("Bit.Vector.Bounded.init(capacity:_:)", expected: 1) {
                do { Benchmark.consume(try Bit.Vector.Bounded(capacity: Self.boundedCapacity, elements)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Bounded.init(capacity:repeating:count:) allocates its words`() {
            Self.record("Bit.Vector.Bounded.init(capacity:repeating:count:)", expected: 1) {
                do { Benchmark.consume(try Bit.Vector.Bounded(capacity: Self.boundedCapacity, repeating: .one, count: Self.boundedCount)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Bounded.subscript(word:) by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.subscript(word:)", expected: 0) { Benchmark.consume(vector[word: 1]) }
        }

        @Test
        func `Bit.Vector.Bounded.all by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.all", expected: 0) { Benchmark.consume(vector.all.true) }
        }

        @Test
        func `Bit.Vector.Bounded.all.true by hand`() {
            let all = Self.bounded().all
            Self.record("Property.`true`", expected: 0) { Benchmark.consume(all.true) }
        }

        @Test
        func `Bit.Vector.Bounded.all.false by hand`() {
            let all = Self.bounded().all
            Self.record("Property.`false`", expected: 0) { Benchmark.consume(all.false) }
        }

        @Test
        func `Bit.Vector.Bounded.capacity by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.capacity", expected: 0) { Benchmark.consume(vector.capacity.maximum) }
        }

        @Test
        func `Property.maximum by hand`() {
            let capacity = Self.bounded().capacity
            Self.record("Property.maximum", expected: 0) { Benchmark.consume(capacity.maximum) }
        }

        @Test
        func `Property.remaining by hand`() {
            let capacity = Self.bounded().capacity
            Self.record("Property.remaining", expected: 0) { Benchmark.consume(capacity.remaining) }
        }

        @Test
        func `Bit.Vector.Bounded.statistic by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.statistic", expected: 0) { Benchmark.consume(vector.statistic.true) }
        }

        @Test
        func `Bit.Vector.Bounded.statistic.true by hand`() {
            let statistic = Self.bounded().statistic
            Self.record("Property.`true`", expected: 0) { Benchmark.consume(statistic.true) }
        }

        @Test
        func `Bit.Vector.Bounded.statistic.false by hand`() {
            let statistic = Self.bounded().statistic
            Self.record("Property.`false`", expected: 0) { Benchmark.consume(statistic.false) }
        }

        @Test
        func `Bit.Vector.Bounded.count by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.count", expected: 0) { Benchmark.consume(vector.count) }
        }

        @Test
        func `Bit.Vector.Bounded.isEmpty by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.isEmpty", expected: 0) { Benchmark.consume(vector.isEmpty) }
        }

        @Test
        func `Bit.Vector.Bounded.isFull by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.isFull", expected: 0) { Benchmark.consume(vector.isFull) }
        }

        @Test
        func `Bit.Vector.Bounded.first by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.first", expected: 0) { Benchmark.consume(vector.first) }
        }

        @Test
        func `Bit.Vector.Bounded.last by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.last", expected: 0) { Benchmark.consume(vector.last) }
        }

        @Test
        func `Bit.Vector.Bounded.subscript(_:) by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.subscript(_:)", expected: 0) {
                Benchmark.consume(vector[Self.boundedIndex])
            }
        }

        @Test
        func `Bit.Vector.Bounded.get(_:) by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.get(_:)", expected: 0) {
                do { Benchmark.consume(try vector.get(Self.boundedIndex)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Bounded.makeIterator() by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.makeIterator()", expected: 0) {
                var iterator = vector.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Bit.Vector.Bounded.append(_:) by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.append(_:)", expected: 0) {
                do { try vector.append(.one) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Bounded.popLast() by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.popLast()", expected: 0) { Benchmark.consume(vector.popLast()) }
        }

        @Test
        func `Bit.Vector.Bounded.removeLast() by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.removeLast()", expected: 0) { vector.removeLast() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Bounded.removeAll() by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.removeAll()", expected: 0) { vector.removeAll() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Bounded.set(_:) by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.set(_:)", expected: 0) {
                do { try vector.set(Self.boundedIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Bounded.clear(_:) by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.clear(_:)", expected: 0) {
                do { try vector.clear(Self.boundedIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Bounded.toggle(_:) by hand`() {
            var vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.toggle(_:)", expected: 0) {
                do { try vector.toggle(Self.boundedIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Bounded.ones by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.ones", expected: 0) {
                var ones = vector.ones
                Benchmark.consume(ones.next())
            }
        }

        @Test
        func `Bit.Vector.Bounded.zeros by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.zeros", expected: 0) {
                var zeros = vector.zeros
                Benchmark.consume(zeros.next())
            }
        }

        @Test
        func `Bit.Vector.Bounded equality by hand`() {
            let lhs = Self.bounded()
            let rhs = Self.bounded()
            Self.record("Bit.Vector.Bounded.==(_:_:)", expected: 0) { Benchmark.consume(lhs == rhs) }
        }

        @Test
        func `Bit.Vector.Bounded.hash(into:) by hand`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.hash(into:)", expected: 0) {
                var hasher = Hasher()
                vector.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Bit.Vector.Bounded.description builds one string`() {
            let vector = Self.bounded()
            Self.record("Bit.Vector.Bounded.description", expected: 1) { Benchmark.consume(vector.description) }
        }
    }
#endif
