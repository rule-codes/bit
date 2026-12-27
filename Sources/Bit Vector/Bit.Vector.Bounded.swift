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
        public struct Bounded: Sendable {
            @usableFromInline
            let _capacity: Index<Bit>.Count

            @usableFromInline
            package var _storage: ContiguousArray<UInt>

            @usableFromInline
            package var _count: Index<Bit>.Count

            @inlinable
            public init(capacity: Index<Bit>.Count) {
                self._capacity = capacity
                self._storage = Bit.Pack<UInt>._zeros(capacity)
                self._count = .zero
            }

            @inlinable
            public init(count: Index<Bit>.Count) {
                self.init(capacity: count)
                self._count = count
            }

            @inlinable
            public init(capacity: Index<Bit>.Count, count: Index<Bit>.Count) throws(Self.Error) {
                guard count <= capacity else {
                    throw .overflow
                }
                self.init(capacity: capacity)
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

            @inlinable
            public init(
                capacity: Index<Bit>.Count,
                repeating bit: Bit,
                count: Index<Bit>.Count
            ) throws(Self.Error) {
                try self.init(capacity: capacity, count: count)
                if bit == .one {
                    Self._set(&self)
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
        public var isFull: Bool { _count >= _capacity }
    }

    extension Bit.Vector.Bounded: Swift::Sequence {

        public typealias Iterator = __BitVectorIterator<Self>

        @inlinable
        public func makeIterator() -> Iterator {
            __BitVectorIterator(self)
        }

        @inlinable
        mutating func _append(_ value: Bool) throws(Self.Error) {
            guard _count < _capacity else {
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

    extension Bit.Vector.Bounded {

        @inlinable
        public var ones: Bit.Vector.Ones.Bounded {
            __BitVectorIndices(self, bit: .one, words: _storage.count)
        }
    }

    extension Bit.Vector.Bounded: Equatable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs._matches(rhs)
        }
    }

    extension Bit.Vector.Bounded: Hashable {

        @inlinable
        public func hash(into hasher: inout Hasher) {
            _feed(&hasher)
        }
    }

    extension Bit.Vector.Bounded: CustomStringConvertible {

        public var description: String {
            var text = String()
            text.reserveCapacity(128)
            text += "Bit.Vector.Bounded("
            for bit in prefix(64) {
                text += bit ? "1" : "0"
            }
            if Int(clamping: _count) > 64 {
                text += "..."
            }
            text += ", capacity: "
            text += String(Int(clamping: _capacity))
            text += ")"
            return text
        }
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public var zeros: Bit.Vector.Zeros.Bounded {
            __BitVectorIndices(self, bit: .zero, words: _storage.count)
        }
    }
#endif
