#if Vector
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    import Property
    public import Tagged

    extension Bit.Vector {

        public struct Bounded: Sendable {
            @usableFromInline
            let _capacity: Index<Bit>.Count

            @usableFromInline
            package var _storage: ContiguousArray<UInt>

            @usableFromInline
            package var _count: Index<Bit>.Count

            @inlinable
            public init(capacity: Index<Bit>.Count) {
                let pack = Bit.Pack<UInt>(count: capacity, bitsPerWord: .width)
                self._capacity = capacity
                self._storage = ContiguousArray(repeating: 0, count: pack.words.count)
                self._count = .zero
            }

            @inlinable
            public init(capacity: Index<Bit>.Count, count: Index<Bit>.Count) throws(Self.Error) {
                guard count <= capacity else {
                    throw .overflow
                }
                let pack = Bit.Pack<UInt>(count: capacity, bitsPerWord: .width)
                self._capacity = capacity
                self._storage = ContiguousArray(repeating: 0, count: pack.words.count)
                self._count = count
            }

            @inlinable
            public init<S: Swift::Sequence>(capacity: Index<Bit>.Count, _ elements: S) throws(Self.Error)
            where S.Element == Bool {
                self.init(capacity: capacity)
                for element in elements {
                    try _append(element)
                }
            }

            @available(*, deprecated, message: "rewrite: .init(capacity: $0, repeating: Bit($1), count: $2)")
            @inlinable
            public init(
                capacity: Index<Bit>.Count,
                repeating value: Bool,
                count: Index<Bit>.Count
            ) throws(Self.Error) {
                try self.init(capacity: capacity, repeating: Bit(value), count: count)
            }

            @inlinable
            public init(
                capacity: Index<Bit>.Count,
                repeating bit: Bit,
                count: Index<Bit>.Count
            ) throws(Self.Error) {
                let value = bit == .one
                guard count <= capacity else {
                    throw .overflow
                }
                let pack = Bit.Pack<UInt>(count: capacity, bitsPerWord: .width)
                self._capacity = capacity
                self._storage = ContiguousArray(repeating: value ? ~0 : 0, count: pack.words.count)
                self._count = count

                if value && count > .zero {
                    let countPack = Bit.Pack<UInt>(count: count, bitsPerWord: .width)
                    if countPack.bits.unused > .zero {

                        let lastWord = {
                            do {
                                return try countPack.words.count.map(Ordinal.init).predecessor.exact()
                            } catch {
                                preconditionFailure("The last word index exists because the bit count is positive")
                            }
                        }()
                        let mask: UInt = ~0 >> countPack.bits.unused
                        _storage[lastWord] = mask
                    }

                    let countWords = Int(bitPattern: countPack.words.count)
                    (countWords..<_storage.count).forEach { i in
                        _storage[i] = 0
                    }
                }
            }

        }
    }

    extension Bit.Vector.Bounded {

        public typealias Error = __BitVectorBoundedError
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public var count: Index<Bit>.Count { _count }

        @inlinable
        public var isEmpty: Bool { _count == .zero }

        @inlinable
        public var isFull: Bool { _count >= _capacity }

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

    extension Bit.Vector.Bounded {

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

    extension Bit.Vector.Bounded: Swift::Sequence {

        public typealias Iterator = __BitVectorIterator<Self>

        @inlinable
        public func makeIterator() -> Iterator {
            __BitVectorIterator(self)
        }

        @usableFromInline
        mutating func _append(_ value: Bool) throws(Self.Error) {
            guard _count < _capacity else {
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
            (0..<_storage.count).forEach { i in
                _storage[i] = 0
            }
            _count = .zero
        }
    }

    extension Bit.Vector.Bounded {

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

    extension Bit.Vector.Bounded {

        @inlinable
        public var ones: Bit.Vector.Ones.Bounded {
            __BitVectorIndices(self, bit: .one, words: _storage.count)
        }
    }

    extension Bit.Vector.Bounded: Equatable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            guard lhs._count == rhs._count else { return false }
            let pack = Bit.Pack<UInt>(count: lhs._count, bitsPerWord: .width)
            let end = pack.words.count.map(Ordinal.init)
            var w: Tagged<UInt, Ordinal> = .zero
            while w < end {
                if lhs._storage[w] != rhs._storage[w] { return false }
                w += Tagged<UInt, Cardinal>.one
            }
            return true
        }
    }

    extension Bit.Vector.Bounded: Hashable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            let pack = Bit.Pack<UInt>(count: _count, bitsPerWord: .width)
            let end = pack.words.count.map(Ordinal.init)
            hasher.combine(_count)
            var w: Tagged<UInt, Ordinal> = .zero
            while w < end {
                hasher.combine(_storage[w])
                w += Tagged<UInt, Cardinal>.one
            }
        }
    }

    extension Bit.Vector.Bounded: CustomStringConvertible {

        public var description: String {
            let bits = prefix(64).map { $0 ? "1" : "0" }.joined()
            let suffix = Int(clamping: _count) > 64 ? "..." : ""
            return "Bit.Vector.Bounded(\(bits)\(suffix), capacity: \(Int(clamping: _capacity)))"
        }
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public mutating func take() -> Bit.Vector.Bounded {
            var empty = Bit.Vector.Bounded(capacity: _capacity)
            swap(&self, &empty)
            return empty
        }
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public var zeros: Bit.Vector.Zeros.Bounded {
            __BitVectorIndices(self, bit: .zero, words: _storage.count)
        }
    }
#endif
