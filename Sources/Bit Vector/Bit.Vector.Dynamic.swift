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
                self._storage = Bit.Pack<UInt>._zeros(count)
                self._count = count
            }

            @inlinable
            public init(repeating bit: Bit, count: Index<Bit>.Count) {
                self.init(count: count)
                if bit == .one {
                    Self._set(&self)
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
            self.init()
            _storage.reserveCapacity(inline._wordExtent)
            for offset in inline._offsets() {
                _storage.append(inline._load(offset))
            }
            _count = inline._count
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public init(words: some Swift::Sequence<UInt>, count: Index<Bit>.Count) {
            self.init()
            let extent = Bit.Pack<UInt>._extent(count)
            _storage.reserveCapacity(extent)
            _storage.append(contentsOf: words.prefix(extent))
            _count = count
            _fit()
            _trim()
        }

        @inlinable
        public var words: ContiguousArray<UInt> { _storage }

        @inlinable
        public var capacity: Index<Bit>.Count {
            Bit.Pack<UInt>._capacity(words: _storage.capacity)
        }

        @inlinable
        public mutating func reserve(minimum: Index<Bit>.Count) {
            _storage.reserveCapacity(Bit.Pack<UInt>._extent(minimum))
        }
    }

    extension Bit.Vector.Dynamic: Swift::Sequence {

        public typealias Iterator = __BitVectorIterator<Self>

        @inlinable
        public func makeIterator() -> Iterator {
            __BitVectorIterator(self)
        }

        @inlinable
        mutating func _append(_ value: Bool) {
            if Int(bitPattern: Bit.Pack<UInt>.Location(count: _count).word) >= _storage.count {
                _storage.append(0)
            }
            if value {
                _update(_count.map(Ordinal.init)) { $0 | $1 }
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
            let index = _count.map(Ordinal.init)
            let value = _holds(index)
            _update(index) { $0 & ~$1 }
            return value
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
            let start = _length
            _count = newCount
            _fit()
            if bit == .one {
                _fill(at: start, length: _length &- start)
            }
            _trim()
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
            lhs._matches(rhs)
        }
    }

    extension Bit.Vector.Dynamic: Hashable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            _feed(&hasher)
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
