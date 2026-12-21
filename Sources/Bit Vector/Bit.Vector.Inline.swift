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
                let value = bit == .one
                guard count <= Self._capacity else {
                    throw .overflow
                }
                self._storage = InlineArray(repeating: value ? ~0 : 0)
                self._count = count

                if value && count > .zero {
                    let pack = Bit.Pack<UInt>(count: count)
                    if pack.bits.unused > .zero {
                        let lastWordIndex = {
                            do {
                                return try pack.words.count.map(Ordinal.init).predecessor.exact()
                            } catch {
                                preconditionFailure("The last word index exists because the bit count is positive")
                            }
                        }()
                        let mask = (Bit.Pattern<UInt>.Mask.ones >> pack.bits.unused).underlying
                        _storage[lastWordIndex] = mask
                    }

                    let countWords = Int(bitPattern: pack.words.count)
                    for i in (countWords..<wordCount) {
                        _storage[i] = 0
                    }
                }
            }
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public static var _capacity: Index<Bit>.Count {
            Tagged<Bit, Cardinal>(
                _unchecked: Cardinal(UInt(wordCount * UInt.bitWidth))
            )
        }

        public typealias Error = __BitVectorInlineError
    }

    extension Bit.Vector.Inline {
        @inlinable
        public var count: Index<Bit>.Count { _count }

        @inlinable
        public var isEmpty: Bool { _count == .zero }

        @inlinable
        public var isFull: Bool { _count >= Self._capacity }

        @inlinable
        public var first: Bool? {
            guard _count > .zero else { return nil }
            return (_storage[0] & 1) != 0
        }

        @inlinable
        public var last: Bool? {
            guard _count > .zero else { return nil }
            let lastIndex = _count.subtract.saturating(.one)
            let loc = Bit.Pack<UInt>.Location(count: lastIndex)
            return (_storage[loc.word] & loc.mask) != 0
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public subscript(index: Index<Bit>) -> Bool {
            get {
                precondition(index < _count, "Index out of bounds")
                let loc: Bit.Pack<UInt>.Location = index.location()
                return (_storage[loc.word] & loc.mask) != 0
            }
            set {
                precondition(index < _count, "Index out of bounds")
                let loc: Bit.Pack<UInt>.Location = index.location()
                if newValue {
                    _storage[loc.word] |= loc.mask
                } else {
                    _storage[loc.word] &= ~loc.mask
                }
            }
        }

        @inlinable
        public func get(_ index: Index<Bit>) throws(Self.Error) -> Bool {
            guard index < _count else {
                throw .bounds(index: index, count: _count)
            }
            let loc: Bit.Pack<UInt>.Location = index.location()
            return (_storage[loc.word] & loc.mask) != 0
        }
    }

    extension Bit.Vector.Inline: Swift::Sequence {

        public typealias Iterator = __BitVectorIterator<Self>

        @inlinable
        public func makeIterator() -> Iterator {
            __BitVectorIterator(self)
        }
        @usableFromInline
        mutating func _append(_ value: Bool) throws(Self.Error) {
            guard _count < Self._capacity else {
                throw .overflow
            }
            let loc = Bit.Pack<UInt>.Location(count: _count)
            if value {
                _storage[loc.word] |= loc.mask
            }
            _count += .one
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
            let loc = Bit.Pack<UInt>.Location(count: _count)
            let value = (_storage[loc.word] & loc.mask) != 0
            _storage[loc.word] &= ~loc.mask
            return value
        }

        @inlinable
        public mutating func removeLast() {
            precondition(_count > .zero, "Cannot remove from empty vector")
            _count = _count.subtract.saturating(.one)
            let loc = Bit.Pack<UInt>.Location(count: _count)
            _storage[loc.word] &= ~loc.mask
        }

        @inlinable
        public mutating func removeAll() {
            for i in (0..<wordCount) {
                _storage[i] = 0
            }
            _count = .zero
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public mutating func set(_ index: Index<Bit>) throws(Self.Error) {
            guard index < _count else {
                throw .bounds(index: index, count: _count)
            }
            let loc: Bit.Pack<UInt>.Location = index.location()
            _storage[loc.word] |= loc.mask
        }

        @inlinable
        public mutating func clear(_ index: Index<Bit>) throws(Self.Error) {
            guard index < _count else {
                throw .bounds(index: index, count: _count)
            }
            let loc: Bit.Pack<UInt>.Location = index.location()
            _storage[loc.word] &= ~loc.mask
        }

        @inlinable
        public mutating func toggle(_ index: Index<Bit>) throws(Self.Error) {
            guard index < _count else {
                throw .bounds(index: index, count: _count)
            }
            let loc: Bit.Pack<UInt>.Location = index.location()
            _storage[loc.word] ^= loc.mask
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
            guard lhs._count == rhs._count else { return false }
            for i in 0..<wordCount {
                if lhs._storage[i] != rhs._storage[i] { return false }
            }
            return true
        }
    }

    extension Bit.Vector.Inline: Hashable {
        @inlinable
        public func hash(into hasher: inout Hasher) {
            hasher.combine(_count)
            for i in (0..<wordCount) {
                hasher.combine(_storage[i])
            }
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
