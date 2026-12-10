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
            Tagged<Bit, Cardinal>(
                _unchecked: Cardinal(UInt(wordCount * UInt.bitWidth))
            )
        }
    }

    extension Bit.Vector.Static {
        @inlinable
        public subscript(index: Index<Bit>) -> Bool {
            get {
                let location = Bit.Pack<UInt>.Location(index: index, bitsPerWord: .width)
                return (_storage[location.word] & location.mask) != 0
            }
            set {
                let location = Bit.Pack<UInt>.Location(index: index, bitsPerWord: .width)
                if newValue {
                    _storage[location.word] |= location.mask
                } else {
                    _storage[location.word] &= ~location.mask
                }
            }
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
        public mutating func toggle(_ index: Index<Bit>) {
            precondition(index < Self.capacity, "Index out of bounds")
            let location = Bit.Pack<UInt>.Location(index: index, bitsPerWord: .width)
            _storage[location.word] ^= location.mask
        }
    }

    extension Bit.Vector.Static {
        @inlinable
        public var zeros: Bit.Vector.Zeros.Static<wordCount> {
            __BitVectorIndices(self, bit: .zero, words: wordCount)
        }
    }
#endif
