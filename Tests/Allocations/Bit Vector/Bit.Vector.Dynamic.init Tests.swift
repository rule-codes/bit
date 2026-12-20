#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Vector
    import Testing

    extension Allocations {
        @Test
        func `Bit.Vector.Dynamic.init(_: S) allocates the words it keeps`() {
            Self.record("Bit.Vector.Dynamic.init(_: S)", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic([true]))
            }
        }
    }
#endif
