#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        static let packIndex: Index<Bit> = 70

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
    }
#endif
