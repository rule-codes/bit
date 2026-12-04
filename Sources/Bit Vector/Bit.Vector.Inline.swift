#if Vector
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    import Property
    public import Tagged

    extension Bit.Vector {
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

            @available(*, deprecated, message: "rewrite: .init(repeating: Bit($0), count: $1)")
            @inlinable
            public init(repeating value: Bool, count: Index<Bit>.Count) throws(Self.Error) {
                try self.init(repeating: Bit(value), count: count)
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
                    let pack = Bit.Pack<UInt>(count: count, bitsPerWord: .width)
                    if pack.bits.unused > .zero {
                        let lastWordIndex = {
                            do {
                                return try pack.words.count.map(Ordinal.init).predecessor.exact()
                            } catch {
                                preconditionFailure("The last word index exists because the bit count is positive")
                            }
                        }()
                        let mask: UInt = ~0 >> pack.bits.unused
                        _storage[lastWordIndex] = mask
                    }

                    let countWords = Int(bitPattern: pack.words.count)
                    (countWords..<wordCount).forEach { i in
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
            let loc = Bit.Pack<UInt>.Location(count: lastIndex, bitsPerWord: .width)
            return (_storage[loc.word] & loc.mask) != 0
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public subscript(index: Index<Bit>) -> Bool {
            get {
                precondition(index < _count, "Index out of bounds")
                let loc: Bit.Pack<UInt>.Location = index.location(bitsPerWord: .width)
                return (_storage[loc.word] & loc.mask) != 0
            }
            set {
                precondition(index < _count, "Index out of bounds")
                let loc: Bit.Pack<UInt>.Location = index.location(bitsPerWord: .width)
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
            let loc: Bit.Pack<UInt>.Location = index.location(bitsPerWord: .width)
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
            let loc = Bit.Pack<UInt>.Location(count: _count, bitsPerWord: .width)
            if value {
                _storage[loc.word] |= loc.mask
            }
            _count += .one
        }

        @inlinable
        public mutating func append(_ bit: Bit) throws(Self.Error) {
            try _append(bit == .one)
        }

        @available(*, deprecated, message: "rewrite: append(Bit($0))")
        @inlinable
        public mutating func append(_ value: Bool) throws(Self.Error) {
            try append(Bit(value))
        }

        @discardableResult
        @inlinable
        public mutating func popLast() -> Bool? {
            guard _count > .zero else { return nil }
            _count = _count.subtract.saturating(.one)
            let loc = Bit.Pack<UInt>.Location(count: _count, bitsPerWord: .width)
            let value = (_storage[loc.word] & loc.mask) != 0
            _storage[loc.word] &= ~loc.mask
            return value
        }

        @inlinable
        public mutating func removeLast() {
            precondition(_count > .zero, "Cannot remove from empty vector")
            _count = _count.subtract.saturating(.one)
            let loc = Bit.Pack<UInt>.Location(count: _count, bitsPerWord: .width)
            _storage[loc.word] &= ~loc.mask
        }

        @inlinable
        public mutating func removeAll() {
            (0..<wordCount).forEach { i in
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
            let loc: Bit.Pack<UInt>.Location = index.location(bitsPerWord: .width)
            _storage[loc.word] |= loc.mask
        }

        @inlinable
        public mutating func clear(_ index: Index<Bit>) throws(Self.Error) {
            guard index < _count else {
                throw .bounds(index: index, count: _count)
            }
            let loc: Bit.Pack<UInt>.Location = index.location(bitsPerWord: .width)
            _storage[loc.word] &= ~loc.mask
        }

        @inlinable
        public mutating func toggle(_ index: Index<Bit>) throws(Self.Error) {
            guard index < _count else {
                throw .bounds(index: index, count: _count)
            }
            let loc: Bit.Pack<UInt>.Location = index.location(bitsPerWord: .width)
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
            (0..<wordCount).forEach { i in
                hasher.combine(_storage[i])
            }
        }
    }

    extension Bit.Vector.Inline: CustomStringConvertible {
        public var description: String {
            let bits = prefix(64).map { $0 ? "1" : "0" }.joined()
            let suffix = Int(clamping: _count) > 64 ? "..." : ""
            return "Bit.Vector.Inline<\(wordCount)>(\(bits)\(suffix))"
        }
    }

    extension Bit.Vector.Inline {
        @inlinable
        public var zeros: Bit.Vector.Zeros.Inline<wordCount> {
            __BitVectorIndices(self, bit: .zero, words: wordCount)
        }
    }
#endif
