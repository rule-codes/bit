#if Vector
    public import Bit
    import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector {
        @frozen public struct Static<let wordCount: Int>: Sendable {
            @usableFromInline
            package var _storage: InlineArray<wordCount, UInt>

            @inlinable
            public init() {
                self._storage = InlineArray(repeating: 0)
            }
        }
    }

    extension Bit.Vector.Static {
        @inlinable
        public static var capacity: Index<Bit>.Count {
            Bit.Pack<UInt>._capacity(words: wordCount)
        }
    }

    extension Bit.Vector.Static {
        @inlinable
        public var count: Index<Bit>.Count { Self.capacity }

        @inlinable
        public var isEmpty: Bool { _isClear }

        @inlinable
        public var isFull: Bool { _isSet }
    }

    extension Bit.Vector.Static {
        @inlinable
        public var ones: Bit.Vector.Ones.Static<wordCount> {
            __BitVectorIndices(self, bit: .one, words: wordCount)
        }
    }

    extension Bit.Vector.Static {
        @inlinable
        public var zeros: Bit.Vector.Zeros.Static<wordCount> {
            __BitVectorIndices(self, bit: .zero, words: wordCount)
        }
    }
#endif
