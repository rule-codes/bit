#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Ratio
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let packIndex: Index<Bit> = 70
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let packLocation = Bit.Pack<UInt>.Location(index: 70)

        @Test
        func `Bit.Pack.Location.init(word:bit:mask:) by hand`() {
            let location = Self.packLocation
            Self.record("Bit.Pack.Location.init(word:bit:mask:)", expected: 0) {
                Benchmark.consume(Bit.Pack<UInt>.Location(word: location.word, bit: location.bit, mask: location.mask))
            }
        }

        @Test
        func `Bit.Pack.Location.init(word:bit:) by hand`() {
            let location = Self.packLocation
            Self.record("Bit.Pack.Location.init(word:bit:)", expected: 0) {
                Benchmark.consume(Bit.Pack<UInt>.Location(word: location.word, bit: location.bit))
            }
        }

        @Test
        func `Bit.Pack.Location.init(index:bitsPerWord:) by hand`() {
            let bitsPerWord = Ratio<UInt, Bit>.width
            Self.record("Bit.Pack.Location.init(index:bitsPerWord:)", expected: 0) {
                Benchmark.consume(Bit.Pack<UInt>.Location(index: Self.packIndex, bitsPerWord: bitsPerWord))
            }
        }

        @Test
        func `Bit.Pack.Location.init(index:) by hand`() {
            Self.record("Bit.Pack.Location.init(index:)", expected: 0) {
                Benchmark.consume(Bit.Pack<UInt>.Location(index: Self.packIndex))
            }
        }

        @Test
        func `Index.location() by hand`() {
            Self.record("Index<Bit>.location()", expected: 0) {
                let location: Bit.Pack<UInt>.Location = Self.packIndex.location()
                Benchmark.consume(location)
            }
        }

        @Test
        func `Index.location(bitsPerWord:) by hand`() {
            let bitsPerWord = Ratio<UInt, Bit>.width
            Self.record("Index<Bit>.location(bitsPerWord:)", expected: 0) {
                Benchmark.consume(Self.packIndex.location(bitsPerWord: bitsPerWord))
            }
        }
    }
#endif
