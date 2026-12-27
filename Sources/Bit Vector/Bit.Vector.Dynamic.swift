#if Vector
    public import Bit_Pattern
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    import Ownership
    public import Property
    public import Tagged

    extension Bit.Vector {

        // UNFROZEN: storage is an implementation detail and may change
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
                let pack = Bit.Pack<UInt>(count: count)
                self._storage = ContiguousArray(repeating: 0, count: Int(clamping: pack.words.count))
                self._count = count
            }

            @inlinable
            public init(repeating bit: Bit, count: Index<Bit>.Count) {
                let value = bit == .one
                let pack = Bit.Pack<UInt>(count: count)
                self._storage = ContiguousArray(repeating: value ? ~0 : 0, count: Int(clamping: pack.words.count))
                self._count = count

                if value && count > .zero && pack.bits.unused > .zero {
                    let mask = (Bit.Pattern<UInt>.Mask.ones >> pack.bits.unused).underlying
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
            let loc = Bit.Pack<UInt>.Location(count: lastIndex)
            return (_storage[loc.word] & loc.mask) != 0
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public subscript(index: Index<Bit>) -> Bool {
            get {
                precondition(index < _count)
                let loc: Bit.Pack<UInt>.Location = index.location()
                return (_storage[loc.word] & loc.mask) != 0
            }
            set {
                precondition(index < _count)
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
            let pack = Bit.Pack<UInt>(count: inline._count)
            let end = pack.words.count.map(Ordinal.init)
            self._storage = ContiguousArray<UInt>()
            self._storage.reserve(minimum: pack.words.count)
            var w: Tagged<UInt, Ordinal> = .zero
            while w < end {
                self._storage.append(inline._storage[w])
                w += Tagged<UInt, Cardinal>.one
            }
            self._count = inline._count
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public init(words: some Swift::Sequence<UInt>, count: Index<Bit>.Count) {
            let needed = Int(bitPattern: Bit.Pack<UInt>(count: count).words.count)
            var storage = ContiguousArray(words.prefix(needed))
            if storage.count < needed {
                storage.append(contentsOf: repeatElement(0, count: needed - storage.count))
            }
            self._storage = storage
            self._count = count
            _trim()
        }

        @inlinable
        public var words: ContiguousArray<UInt> { _storage }

        @inlinable
        public var capacity: Index<Bit>.Count {
            Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(_storage.capacity * UInt.bitWidth)))
        }

        @inlinable
        public mutating func reserve(minimum: Index<Bit>.Count) {
            _storage.reserveCapacity(Int(bitPattern: Bit.Pack<UInt>(count: minimum).words.count))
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
            let loc = Bit.Pack<UInt>.Location(count: _count)

            if Int(bitPattern: loc.word) >= _storage.count {
                _storage.append(0)
            }

            if value {
                _storage[loc.word] |= loc.mask
            }

            _count = _count.add.saturating(.one)
        }

        @inlinable
        public mutating func append(_ bit: Bit) {
            _append(bit == .one)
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
            precondition(_count > .zero)
            _count = _count.subtract.saturating(.one)
            let loc = Bit.Pack<UInt>.Location(count: _count)
            _storage[loc.word] &= ~loc.mask
        }

        @inlinable
        public mutating func removeAll(capacity: Bit.Vector.Retention = .released) {
            _storage.removeAll(keepingCapacity: capacity == .kept)
            _count = .zero
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public mutating func resize(to newCount: Index<Bit>.Count, fill bit: Bit = .zero) {
            let fill = bit == .one
            let newPack = Bit.Pack<UInt>(count: newCount)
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
                let oldLoc = Bit.Pack<UInt>.Location(count: _count)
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
                let mask = (Bit.Pattern<UInt>.Mask.ones >> newPack.bits.unused).underlying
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
            let used = Int(bitPattern: Bit.Pack<UInt>(count: lhs._count).words.count)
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
            let used = Int(bitPattern: Bit.Pack<UInt>(count: _count).words.count)
            for i in 0..<used {
                hasher.combine(_storage[i])
            }
        }
    }

    extension Bit.Vector.Dynamic: CustomStringConvertible {

        public var description: String {
            var text = String()
            text.reserveCapacity(96)
            text += "Bit.Vector.Dynamic("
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
#endif
