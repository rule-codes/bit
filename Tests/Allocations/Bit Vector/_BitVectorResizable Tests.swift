#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        private static func resizable() -> Bit.Vector.Inline<4> {
            var vector = Bit.Vector.Inline<4>()
            do { try vector.insert(repeating: .one, count: 100, at: 0) } catch {}
            return vector
        }

        @Test
        func `_BitVectorResizable insert by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorResizable.insert(_:at:)", expected: 0) {
                do { try vector.insert(.one, at: 5) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorResizable insert repeating by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorResizable.insert(repeating:count:at:)", expected: 0) {
                do { try vector.insert(repeating: .one, count: 70, at: 5) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorResizable insert contentsOf by hand`() {
            var vector = Self.resizable()
            let other = Self.resizable()
            Self.record("_BitVectorResizable.insert(contentsOf:at:)", expected: 0) {
                do { try vector.insert(contentsOf: other, at: 5) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorResizable fill by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorResizable.fill(_:with:)", expected: 0) {
                do { try vector.fill(5..<90, with: .one) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorResizable toggle range by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorResizable.toggle(_: Swift::Range<Index<Bit>>)", expected: 0) {
                do { try vector.toggle(5..<90) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorResizable remove at by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorResizable.remove(at:)", expected: 0) {
                do { Benchmark.consume(try vector.remove(at: 5)) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorResizable remove range by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorResizable.remove(_:)", expected: 0) {
                do { try vector.remove(5..<90) } catch {}
            }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorValue <<= by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorValue.<<=(_:_:)", expected: 0) { vector <<= 5 }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorValue >>= by hand`() {
            var vector = Self.resizable()
            Self.record("_BitVectorValue.>>=(_:_:)", expected: 0) { vector >>= 5 }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorValue << by hand`() {
            let vector = Self.resizable()
            Self.record("_BitVectorValue.<<(_:_:)", expected: 0) { Benchmark.consume(vector << 5) }
            Benchmark.consume(vector.count)
        }

        @Test
        func `_BitVectorValue >> by hand`() {
            let vector = Self.resizable()
            Self.record("_BitVectorValue.>>(_:_:)", expected: 0) { Benchmark.consume(vector >> 5) }
            Benchmark.consume(vector.count)
        }

        @Test
        func `Bit.Vector.Dynamic.init(words:count:) by hand`() {
            let words: [UInt] = [1, 2, 3]
            Self.record("Bit.Vector.Dynamic.init(words:count:)", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic(words: words, count: 150))
            }
        }

        @Test
        func `Bit.Vector.Dynamic.reserve(minimum:) by hand`() {
            var vector = Bit.Vector.Dynamic()
            Self.record("Bit.Vector.Dynamic.reserve(minimum:)", expected: 1) { vector.reserve(minimum: 1000) }
            Benchmark.consume(vector.count)
        }
    }
#endif
