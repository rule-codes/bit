#if Vector
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    public import Ownership
    public import Property
    public import Tagged

    extension Bit.Vector {

        public struct Dynamic: Sendable {
            @usableFromInline
            var _storage: ContiguousArray<UInt>

            @usableFromInline
            var _count: Index<Bit>.Count

            @inlinable
            public init() {
                self._storage = []
                self._count = .zero
            }

            @inlinable
            public init(count: Index<Bit>.Count) {
                let pack = Bit.Pack<UInt>(count: count, bitsPerWord: .width)
                self._storage = ContiguousArray(repeating: 0, count: pack.words.count)
                self._count = count
            }

            @available(*, deprecated, message: "rewrite: .init(repeating: Bit($0), count: $1)")
            @inlinable
            public init(repeating value: Bool, count: Index<Bit>.Count) {
                self.init(repeating: Bit(value), count: count)
            }

            @inlinable
            public init(repeating bit: Bit, count: Index<Bit>.Count) {
                let value = bit == .one
                let pack = Bit.Pack<UInt>(count: count, bitsPerWord: .width)
                self._storage = ContiguousArray(repeating: value ? ~0 : 0, count: pack.words.count)
                self._count = count

                if value && count > .zero && pack.bits.unused > .zero {
                    let mask: UInt = ~0 >> pack.bits.unused
                    _storage[_storage.endIndex - 1] = mask
                }
            }

            @inlinable
            public init<S: Swift::Sequence>(_ elements: S) where S.Element == Bool {
                self.init()
                for element in elements {
                    _append(element)
                }
            }

            @inlinable
            public init<S: Swift::Sequence>(_ elements: S) where S.Element == Bit {
                self.init()
                for element in elements {
                    _append(element == .one)
                }
            }

        }
    }

    extension Bit.Vector.Dynamic {

        public typealias Error = __BitVectorDynamicError
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public var count: Index<Bit>.Count { _count }

        @inlinable
        public var isEmpty: Bool { _count == .zero }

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

        @usableFromInline
        var _wordCount: Int { _storage.count }
    }

    extension Bit.Vector.Dynamic {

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

    extension Bit.Vector.Dynamic {

        @inlinable
        public init(_ bounded: Bit.Vector.Bounded) {
            self._storage = bounded._storage
            self._count = bounded._count
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public init<let wordCount: Int>(_ inline: Bit.Vector.Inline<wordCount>) {
            let pack = Bit.Pack<UInt>(count: inline._count, bitsPerWord: .width)
            let end = pack.words.count.map(Ordinal.init)
            self._storage = ContiguousArray<UInt>()
            self._storage.reserveCapacity(pack.words.count)
            var w: Tagged<UInt, Ordinal> = .zero
            while w < end {
                self._storage.append(inline._storage[w])
                w += Tagged<UInt, Cardinal>.one
            }
            self._count = inline._count
        }
    }

    extension Bit.Vector.Dynamic: Swift::Sequence {

        public typealias Iterator = __BitVectorIterator<Self>

        @inlinable
        public func makeIterator() -> Iterator {
            __BitVectorIterator(self)
        }

        @usableFromInline
        mutating func _append(_ value: Bool) {
            let loc = Bit.Pack<UInt>.Location(count: _count, bitsPerWord: .width)

            if Int(bitPattern: loc.word) >= _storage.count {
                _storage.append(0)
            }

            if value {
                _storage[loc.word] |= loc.mask
            }

            _count += .one
        }

        @inlinable
        public mutating func append(_ bit: Bit) {
            _append(bit == .one)
        }

        @available(*, deprecated, message: "rewrite: append(Bit($0))")
        @inlinable
        public mutating func append(_ value: Bool) {
            append(Bit(value))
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

        /// Removes every bit. With `.released` (the default) the words are freed; with `.kept` they stay
        /// allocated for the bits appended next.
        @inlinable
        public mutating func removeAll(capacity: Bit.Vector.Retention = .released) {
            _storage.removeAll(keepingCapacity: capacity == .kept)
            _count = .zero
        }

        @available(*, deprecated, message: "rewrite: removeAll(capacity: $0 ? .kept : .released)")
        @inlinable
        public mutating func removeAll(keepingCapacity: Bool) {
            removeAll(capacity: keepingCapacity ? .kept : .released)
        }
    }

    extension Bit.Vector.Dynamic {

        @available(*, deprecated, message: "rewrite: resize(to: $0, fill: Bit($1))")
        @inlinable
        public mutating func resize(to newCount: Index<Bit>.Count, fill: Bool) {
            resize(to: newCount, fill: Bit(fill))
        }

        @inlinable
        public mutating func resize(to newCount: Index<Bit>.Count, fill bit: Bit = .zero) {
            let fill = bit == .one
            let newPack = Bit.Pack<UInt>(count: newCount, bitsPerWord: .width)
            let oldWordCount = _storage.count
            let newWordCount = Int(bitPattern: newPack.words.count)

            if newWordCount > oldWordCount {
                let fillValue: UInt = fill ? ~0 : 0
                _storage.reserveCapacity(newWordCount)
                for _ in oldWordCount..<newWordCount {
                    _storage.append(fillValue)
                }
            } else if newWordCount < oldWordCount {
                _storage.removeLast(oldWordCount - newWordCount)
            }

            if fill && newCount > _count {
                let oldLoc = Bit.Pack<UInt>.Location(count: _count, bitsPerWord: .width)
                var firstFullWord = Int(bitPattern: oldLoc.word)
                if oldLoc.bit > .zero {
                    let highMask: UInt = ~(oldLoc.mask &- 1)
                    _storage[oldLoc.word] |= highMask
                    firstFullWord += 1
                }
                let keptWordCount = Swift.min(oldWordCount, newWordCount)
                if firstFullWord < keptWordCount {
                    for i in (firstFullWord..<keptWordCount) {
                        _storage[i] = ~0
                    }
                }
            }

            _count = newCount

            if newWordCount > 0 && newPack.bits.unused > .zero {
                let lastWord = newWordCount - 1
                let mask: UInt = ~0 >> newPack.bits.unused
                _storage[lastWord] &= mask
            }
        }
    }

    extension Bit.Vector.Dynamic {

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

    extension Bit.Vector.Dynamic {

        @inlinable
        public var ones: Property<Bit.Vector.Ones, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Ones, Self>.Inout(&self)
            }
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public var zeros: Property<Bit.Vector.Zeros, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Zeros, Self>.Inout(&self)
            }
        }
    }

    extension Bit.Vector.Dynamic: Equatable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            guard lhs._count == rhs._count else { return false }
            let used = Int(bitPattern: Bit.Pack<UInt>(count: lhs._count, bitsPerWord: .width).words.count)
            for i in 0..<used {
                if lhs._storage[i] != rhs._storage[i] { return false }
            }
            return true
        }
    }

    extension Bit.Vector.Dynamic: Hashable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            hasher.combine(_count)
            let used = Int(bitPattern: Bit.Pack<UInt>(count: _count, bitsPerWord: .width).words.count)
            for i in 0..<used {
                hasher.combine(_storage[i])
            }
        }
    }

    extension Bit.Vector.Dynamic: CustomStringConvertible {

        public var description: String {
            let bits = prefix(64).map { $0 ? "1" : "0" }.joined()
            let suffix = Int(clamping: _count) > 64 ? "..." : ""
            return "Bit.Vector.Dynamic(\(bits)\(suffix))"
        }
    }
#endif
