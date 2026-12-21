#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let dynamicCount: Index<Bit>.Count = 130
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let dynamicGrownCount: Index<Bit>.Count = 300
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let dynamicIndex: Index<Bit> = 67

        static func dynamic() -> Bit.Vector.Dynamic {
            var vector = Bit.Vector.Dynamic(count: Self.dynamicCount)
            do {
                try vector.set(3)
                try vector.set(67)
            } catch {
                preconditionFailure("The indices are below the count")
            }
            return vector
        }

        @Test
        func `Bit.Vector.Dynamic.init(count:) allocates its words`() {
            Self.record("Bit.Vector.Dynamic.init(count:)", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic(count: Self.dynamicCount))
            }
        }

        @Test
        func `Bit.Vector.Dynamic.init(repeating:count:) allocates its words`() {
            Self.record("Bit.Vector.Dynamic.init(repeating:count:)", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic(repeating: .one, count: Self.dynamicCount))
            }
        }

        @Test
        func `Bit.Vector.Dynamic.init(_:) from a bounded vector shares its words`() {
            let bounded = Self.bounded()
            Self.record("Bit.Vector.Dynamic.init(_: Bit.Vector.Bounded)", expected: 0) {
                Benchmark.consume(Bit.Vector.Dynamic(bounded))
            }
        }

        @Test
        func `Bit.Vector.Dynamic.init(_:) from an inline vector allocates its words`() {
            let inline = Self.inline()
            Self.record("Bit.Vector.Dynamic.init(_: Bit.Vector.Inline<wordCount>)", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic(inline))
            }
        }

        @Test
        func `Bit.Vector.Dynamic.subscript(word:) by hand`() {
            let vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.subscript(word:)", expected: 0) { Benchmark.consume(vector[word: 1]) }
        }

        @Test
        func `Bit.Vector.Dynamic.subscript(_:) by hand`() {
            let vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.subscript(_:)", expected: 0) {
                Benchmark.consume(vector[Self.dynamicIndex])
            }
        }

        @Test
        func `Bit.Vector.Dynamic.get(_:) by hand`() {
            let vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.get(_:)", expected: 0) {
                do { Benchmark.consume(try vector.get(Self.dynamicIndex)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Dynamic.resize(to:fill:) allocates when it grows`() {
            var vectors = [Self.dynamic(), Self.dynamic()]
            Self.record("Bit.Vector.Dynamic.resize(to:fill:)", expected: 1) {
                guard var vector = vectors.popLast() else { return }
                vector.resize(to: Self.dynamicGrownCount, fill: .one)
                Benchmark.consume(vector)
            }
        }

        @Test
        func `Bit.Vector.Dynamic.resize(to:fill:) makes no allocation when it shrinks`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.resize(to:fill:)", expected: 0) {
                vector.resize(to: vector.count.subtract.saturating(.one))
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Dynamic.removeLast() by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.removeLast()", expected: 0) { vector.removeLast() }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Dynamic.set(_:) by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.set(_:)", expected: 0) {
                do { try vector.set(Self.dynamicIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Dynamic.clear(_:) by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.clear(_:)", expected: 0) {
                do { try vector.clear(Self.dynamicIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Dynamic.toggle(_:) by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.toggle(_:)", expected: 0) {
                do { try vector.toggle(Self.dynamicIndex) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Dynamic.toggle by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.toggle", expected: 0) {
                do { Benchmark.consume(try vector.toggle.returning(Self.dynamicIndex)) } catch {}
            }
        }

        @Test
        func `Property.Inout.returning(_:) to toggle by hand`() {
            var vector = Self.dynamic()
            Self.record("Property.Inout.returning(_: Index<Bit>)", expected: 0) {
                do { Benchmark.consume(try vector.toggle.returning(Self.dynamicIndex)) } catch {}
            }
        }

        @Test
        func `Property.Inout.returning(_:) to set by hand`() {
            var vector = Self.dynamic()
            Self.record("Property.Inout.returning(_: Index<Bit>)", expected: 0) {
                do { Benchmark.consume(try vector.set.returning(Self.dynamicIndex)) } catch {}
            }
        }

        @Test
        func `Property.Inout.returning(_:) to clear by hand`() {
            var vector = Self.dynamic()
            Self.record("Property.Inout.returning(_: Index<Bit>)", expected: 0) {
                do { Benchmark.consume(try vector.clear.returning(Self.dynamicIndex)) } catch {}
            }
        }

        @Test
        func `Bit.Vector.Dynamic.ones by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.ones", expected: 0) { vector.ones.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Bit.Vector.Dynamic.zeros by hand`() {
            var vector = Self.dynamic()
            Self.record("Bit.Vector.Dynamic.zeros", expected: 0) { vector.zeros.forEach { Benchmark.consume($0) } }
        }

        @Test
        func `Property.Inout.forEach(_:) over ones by hand`() {
            var vector = Self.dynamic()
            Self.record("Property.Inout.forEach(_: (Index<Bit>) -> Void)", expected: 0) {
                vector.ones.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Property.Inout.forEach(_:) over zeros by hand`() {
            var vector = Self.dynamic()
            Self.record("Property.Inout.forEach(_: (Index<Bit>) -> Void)", expected: 0) {
                vector.zeros.forEach { Benchmark.consume($0) }
            }
        }
    }
#endif
