#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let inlineCount: Index<Bit>.Count = 100
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let inlineIndex: Index<Bit> = 67

        static func inline() -> Bit.Vector.Inline<2> {
            do {
                var vector = try Bit.Vector.Inline<2>(count: Self.inlineCount)
                try vector.set(3)
                try vector.set(67)
                return vector
            } catch {
                preconditionFailure("The count is within the capacity")
            }
        }

        @Test
        func `Bit.Vector.Inline.init() by hand`() {
            Self.record("Bit.Vector.Inline.init()", expected: 0) { Benchmark.consume(Bit.Vector.Inline<2>()) }
        }

        @Test
        func `Bit.Vector.Inline.init(count:) by hand`() {
            Self.record("Bit.Vector.Inline.init(count:)", expected: 0) {
                do { Benchmark.consume(try Bit.Vector.Inline<2>(count: Self.inlineCount)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Inline.init(repeating:count:) by hand`() {
            Self.record("Bit.Vector.Inline.init(repeating:count:)", expected: 0) {
                do { Benchmark.consume(try Bit.Vector.Inline<2>(repeating: .one, count: Self.inlineCount)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Inline.subscript(word:) by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.subscript(word:)", expected: 0) { Benchmark.consume(vector[word: 1]) }
        }

        @Test
        func `Bit.Vector.Inline.all by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.all", expected: 0) { Benchmark.consume(vector.all.true) }
        }

        @Test
        func `Bit.Vector.Inline.all.true by hand`() {
            var vector = Self.inline()
            Self.record("Property.Inout.Typed.Valued.`true`", expected: 0) { Benchmark.consume(vector.all.true) }
        }

        @Test
        func `Bit.Vector.Inline.all.false by hand`() {
            var vector = Self.inline()
            Self.record("Property.Inout.Typed.Valued.`false`", expected: 0) { Benchmark.consume(vector.all.false) }
        }

        @Test
        func `Bit.Vector.Inline.capacity by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.capacity", expected: 0) { Benchmark.consume(vector.capacity.maximum) }
        }

        @Test
        func `Property.Inout.Typed.Valued.maximum by hand`() {
            var vector = Self.inline()
            Self.record("Property.Inout.Typed.Valued.maximum", expected: 0) {
                Benchmark.consume(vector.capacity.maximum)
            }
        }

        @Test
        func `Property.Inout.Typed.Valued.remaining by hand`() {
            var vector = Self.inline()
            Self.record("Property.Inout.Typed.Valued.remaining", expected: 0) {
                Benchmark.consume(vector.capacity.remaining)
            }
        }

        @Test
        func `Bit.Vector.Inline.statistic by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.statistic", expected: 0) { Benchmark.consume(vector.statistic.true) }
        }

        @Test
        func `Bit.Vector.Inline.statistic.true by hand`() {
            var vector = Self.inline()
            Self.record("Property.Inout.Typed.Valued.`true`", expected: 0) {
                Benchmark.consume(vector.statistic.true)
            }
        }

        @Test
        func `Bit.Vector.Inline.statistic.false by hand`() {
            var vector = Self.inline()
            Self.record("Property.Inout.Typed.Valued.`false`", expected: 0) {
                Benchmark.consume(vector.statistic.false)
            }
        }

        @Test
        func `Bit.Vector.Inline.count by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.count", expected: 0) { Benchmark.consume(vector.count) }
        }

        @Test
        func `Bit.Vector.Inline.isEmpty by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.isEmpty", expected: 0) { Benchmark.consume(vector.isEmpty) }
        }

        @Test
        func `Bit.Vector.Inline.isFull by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.isFull", expected: 0) { Benchmark.consume(vector.isFull) }
        }

        @Test
        func `Bit.Vector.Inline.first by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.first", expected: 0) { Benchmark.consume(vector.first) }
        }

        @Test
        func `Bit.Vector.Inline.last by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.last", expected: 0) { Benchmark.consume(vector.last) }
        }

        @Test
        func `Bit.Vector.Inline.subscript(_:) by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.subscript(_:)", expected: 0) { Benchmark.consume(vector[Self.inlineIndex]) }
        }

        @Test
        func `Bit.Vector.Inline.get(_:) by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.get(_:)", expected: 0) {
                do { Benchmark.consume(try vector.get(Self.inlineIndex)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Inline.makeIterator() by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.makeIterator()", expected: 0) {
                var iterator = vector.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Bit.Vector.Inline.append(_:) by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.append(_:)", expected: 0) {
                do { try vector.append(.one) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Inline.popLast() by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.popLast()", expected: 0) { Benchmark.consume(vector.popLast()) }
        }

        @Test
        func `Bit.Vector.Inline.removeLast() by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.removeLast()", expected: 0) { vector.removeLast() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Inline.removeAll() by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.removeAll()", expected: 0) { vector.removeAll() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Inline.set(_:) by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.set(_:)", expected: 0) {
                do { try vector.set(Self.inlineIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Inline.clear(_:) by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.clear(_:)", expected: 0) {
                do { try vector.clear(Self.inlineIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Inline.toggle(_:) by hand`() {
            var vector = Self.inline()
            Self.record("Bit.Vector.Inline.toggle(_:)", expected: 0) {
                do { try vector.toggle(Self.inlineIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Inline.ones by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.ones", expected: 0) {
                var ones = vector.ones
                Benchmark.consume(ones.next())
            }
        }

        @Test
        func `Bit.Vector.Inline.zeros by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.zeros", expected: 0) {
                var zeros = vector.zeros
                Benchmark.consume(zeros.next())
            }
        }

        @Test
        func `Bit.Vector.Inline equality by hand`() {
            let lhs = Self.inline()
            let rhs = Self.inline()
            Self.record("Bit.Vector.Inline.==(_:_:)", expected: 0) { Benchmark.consume(lhs == rhs) }
        }

        @Test
        func `Bit.Vector.Inline.hash(into:) by hand`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.hash(into:)", expected: 0) {
                var hasher = Hasher()
                vector.hash(into: &hasher)
                Benchmark.consume(hasher.finalize())
            }
        }

        @Test
        func `Bit.Vector.Inline.description builds one string`() {
            let vector = Self.inline()
            Self.record("Bit.Vector.Inline.description", expected: 1) { Benchmark.consume(vector.description) }
        }
    }
#endif
