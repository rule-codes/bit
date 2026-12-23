#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit
    import Bit_Vector
    import Testing

    extension Allocations {
        @Test
        func `Bit.Vector.Dynamic.init(_: S) from Bool values allocates the words it keeps`() {
            Self.record("Bit.Vector.Dynamic.init(_: S) where S.Element == Bool, S: Sequence", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic([true]))
            }
        }

        @Test
        func `Bit.Vector.Dynamic.init(_: S) from Bit values allocates the words it keeps`() {
            Self.record("Bit.Vector.Dynamic.init(_: S) where S.Element == Bit, S: Sequence", expected: 1) {
                Benchmark.consume(Bit.Vector.Dynamic([Bit.one]))
            }
        }
    }
#endif
