#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Bit_Pattern
    import Testing

    extension Allocations {
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let patternWord: UInt = 0b1011_0110
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let patternIndex: Index<Bit> = 3
        // WHY: set once and never mutated; the optimizer cannot fold the counted call.
        nonisolated(unsafe) static let patternCount: Index<Bit>.Count = 3

        @Test
        func `Bit.Pattern.Ones.Iterator.next() by hand`() {
            var iterator = Bit.Pattern<UInt>.Ones(Self.patternWord).makeIterator()
            Self.record("Bit.Pattern.Ones.Iterator.next()", expected: 0) { Benchmark.consume(iterator.next()) }
        }

        @Test
        func `Bit.Pattern.Ones.rank(below:) by hand`() {
            let ones = Bit.Pattern<UInt>.Ones(Self.patternWord)
            Self.record("Bit.Pattern.Ones.rank(below:)", expected: 0) {
                Benchmark.consume(ones.rank(below: Self.patternIndex))
            }
        }

        @Test
        func `Bit.Pattern.Ones.select(_:) by hand`() {
            let ones = Bit.Pattern<UInt>.Ones(Self.patternWord)
            Self.record("Bit.Pattern.Ones.select(_:)", expected: 0) { Benchmark.consume(ones.select(Self.patternCount)) }
        }

        @Test
        func `Bit.Pattern.Zeros.rank(below:) by hand`() {
            let zeros = Bit.Pattern<UInt>.Zeros(Self.patternWord)
            Self.record("Bit.Pattern.Zeros.rank(below:)", expected: 0) {
                Benchmark.consume(zeros.rank(below: Self.patternIndex))
            }
        }

        @Test
        func `Bit.Pattern.Zeros.select(_:) by hand`() {
            let zeros = Bit.Pattern<UInt>.Zeros(Self.patternWord)
            Self.record("Bit.Pattern.Zeros.select(_:)", expected: 0) {
                Benchmark.consume(zeros.select(Self.patternCount))
            }
        }

        @Test
        func `Bit.Pattern.Mask.low(_:) by hand`() {
            Self.record("Bit.Pattern.Mask.low(_:)", expected: 0) {
                Benchmark.consume(Bit.Pattern<UInt>.Mask.low(Self.patternCount))
            }
        }

        @Test
        func `Bit.Pattern.Mask.high(_:) by hand`() {
            Self.record("Bit.Pattern.Mask.high(_:)", expected: 0) {
                Benchmark.consume(Bit.Pattern<UInt>.Mask.high(Self.patternCount))
            }
        }

        @Test
        func `Bit.Pattern.Mask.bit(_:) by hand`() {
            Self.record("Bit.Pattern.Mask.bit(_:)", expected: 0) {
                Benchmark.consume(Bit.Pattern<UInt>.Mask.bit(Self.patternIndex))
            }
        }

        @Test
        func `Bit.Pattern.Mask shift left by hand`() {
            let mask = Bit.Pattern<UInt>.Mask(Self.patternWord)
            Self.record("Bit.Pattern.Mask.<<(_:_:)", expected: 0) { Benchmark.consume(mask << Self.patternCount) }
        }

        @Test
        func `Bit.Pattern.Mask shift right by hand`() {
            let mask = Bit.Pattern<UInt>.Mask(Self.patternWord)
            Self.record("Bit.Pattern.Mask.>>(_:_:)", expected: 0) { Benchmark.consume(mask >> Self.patternCount) }
        }

        @Test
        func `Bit.Pattern.Mask shift left in place by hand`() {
            var mask = Bit.Pattern<UInt>.Mask(Self.patternWord)
            Self.record("Bit.Pattern.Mask.<<=(_:_:)", expected: 0) { mask <<= Self.patternCount }
            Benchmark.consume(mask)
        }

        @Test
        func `Bit.Pattern.Mask shift right in place by hand`() {
            var mask = Bit.Pattern<UInt>.Mask(Self.patternWord)
            Self.record("Bit.Pattern.Mask.>>=(_:_:)", expected: 0) { mask >>= Self.patternCount }
            Benchmark.consume(mask)
        }

        @Test
        func `Bit.Pattern.Mask.rotated(left:) by hand`() {
            let mask = Bit.Pattern<UInt>.Mask(Self.patternWord)
            Self.record("Bit.Pattern.Mask.rotated(left:)", expected: 0) {
                Benchmark.consume(mask.rotated(left: Self.patternCount))
            }
        }

        @Test
        func `Bit.Pattern.Mask.rotated(right:) by hand`() {
            let mask = Bit.Pattern<UInt>.Mask(Self.patternWord)
            Self.record("Bit.Pattern.Mask.rotated(right:)", expected: 0) {
                Benchmark.consume(mask.rotated(right: Self.patternCount))
            }
        }

        @Test
        func `Bit.Pattern.rotated(_:left:) by hand`() {
            Self.record("Bit.Pattern.rotated(_:left:)", expected: 0) {
                Benchmark.consume(Bit.Pattern<UInt>.rotated(Self.patternWord, left: Self.patternCount))
            }
        }

        @Test
        func `Bit.Pattern.rotated(_:right:) by hand`() {
            Self.record("Bit.Pattern.rotated(_:right:)", expected: 0) {
                Benchmark.consume(Bit.Pattern<UInt>.rotated(Self.patternWord, right: Self.patternCount))
            }
        }

        @Test
        func `FixedWidthInteger.rotated(left:) by hand`() {
            Self.record("Swift::FixedWidthInteger.rotated(left:)", expected: 0) {
                Benchmark.consume(Self.patternWord.rotated(left: Self.patternCount))
            }
        }

        @Test
        func `FixedWidthInteger.rotated(right:) by hand`() {
            Self.record("Swift::FixedWidthInteger.rotated(right:)", expected: 0) {
                Benchmark.consume(Self.patternWord.rotated(right: Self.patternCount))
            }
        }
    }
#endif
