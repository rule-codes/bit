#if Vector
    public import Bit_Pattern
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    import Property
    public import Tagged

    extension Bit.Vector {
        // UNFROZEN: storage is an implementation detail and may change
        public struct Inline<let wordCount: Int>: Sendable {
            @usableFromInline
            package var _storage: InlineArray<wordCount, UInt>

            @usableFromInline
            package var _count: Index<Bit>.Count

            @inlinable
            public init() {
                self._storage = InlineArray(repeating: 0)
                self._count = .zero
            }

            @inlinable
            public init(count: Index<Bit>.Count) throws(Self.Error) {
                guard count <= Self._capacity else {
                    throw .overflow
                }
                self._storage = InlineArray(repeating: 0)
                self._count = count
            }

            @inlinable
            public init(repeating bit: Bit, count: Index<Bit>.Count) throws(Self.Error) {
                try self.init(count: count)
                if bit == .one {
                    Self._set(&self)
                }
            }
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public static var _capacity: Index<Bit>.Count {
            Bit.Pack<UInt>._capacity(words: wordCount)
        }

        public typealias Error = __BitVectorInlineError
    }

    extension Bit.Vector.Inline {
        @inlinable
        public var count: Index<Bit>.Count { _count }

        @inlinable
        public var isFull: Bool { _count >= Self._capacity }
    }

    extension Bit.Vector.Inline: Swift::Sequence {

        public typealias Iterator = __BitVectorIterator<Self>

        @inlinable
        public func makeIterator() -> Iterator {
            __BitVectorIterator(self)
        }
        @inlinable
        mutating func _append(_ value: Bool) throws(Self.Error) {
            guard _count < Self._capacity else {
                throw .overflow
            }
            if value {
                _update(_count.map(Ordinal.init)) { $0 | $1 }
            }
            _count = _count.add.saturating(.one)
        }

        @inlinable
        public mutating func append(_ bit: Bit) throws(Self.Error) {
            try _append(bit == .one)
        }

        @discardableResult
        @inlinable
        public mutating func popLast() -> Bool? {
            guard _count > .zero else { return nil }
            _count = _count.subtract.saturating(.one)
            let index = _count.map(Ordinal.init)
            let value = _holds(index)
            _update(index) { $0 & ~$1 }
            return value
        }

        @inlinable
        public mutating func removeAll() {
            Self._clear(&self)
            _count = .zero
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public var ones: Bit.Vector.Ones.Inline<wordCount> {
            __BitVectorIndices(self, bit: .one, words: wordCount)
        }
    }

    extension Bit.Vector.Inline: Equatable {
        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs._matches(rhs)
        }
    }

    extension Bit.Vector.Inline: Hashable {
        @inlinable
        public func hash(into hasher: inout Hasher) {
            _feed(&hasher)
        }
    }

    extension Bit.Vector.Inline: CustomStringConvertible {
        public var description: String {
            var text = String()
            text.reserveCapacity(112)
            text += "Bit.Vector.Inline<"
            text += String(wordCount)
            text += ">("
            for bit in prefix(64) {
                text += bit ? "1" : "0"
            }
            if Int(clamping: _count) > 64 {
                text += "..."
            }
            text += ")"
            return text
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public var zeros: Bit.Vector.Zeros.Inline<wordCount> {
            __BitVectorIndices(self, bit: .zero, words: wordCount)
        }
    }
#endif
