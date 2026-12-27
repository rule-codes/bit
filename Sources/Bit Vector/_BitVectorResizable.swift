#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Tagged

    extension Bit.Vector {

        public typealias Resizable = _BitVectorResizable
    }

    public protocol _BitVectorResizable: _BitVectorValue {

        static func _bounds(index: Index<Bit>, count: Index<Bit>.Count) -> Failure

        static var _overflow: Failure { get }

        mutating func _resize(count: Index<Bit>.Count) throws(Failure)

        mutating func _grow(to count: Index<Bit>.Count, padding: UInt) throws(Failure)
    }

    extension _BitVectorResizable {

        @inlinable
        public mutating func _grow(to count: Index<Bit>.Count, padding: UInt) throws(Failure) {
            let held = _wordExtent
            try _resize(count: count)
            for offset in _offsets(from: held &* UInt.bitWidth) {
                _store(padding, at: offset)
            }
        }

        @inlinable
        func _count(adding length: Index<Bit>.Count) throws(Failure) -> Index<Bit>.Count {
            do throws(Cardinal.Error) { return try count.add.exact(length) } catch { throw Self._overflow }
        }

        @inlinable
        mutating func _extend(by length: Index<Bit>.Count, repeating bit: Bit) throws(Failure) {
            let start = Int(bitPattern: count)
            try _grow(to: _count(adding: length), padding: bit == .one ? .max : 0)
            let end = Int(bitPattern: count)
            let boundary = (start &+ UInt.bitWidth &- 1) & ~(UInt.bitWidth - 1)
            _combine(at: start, length: Swift.min(end, boundary) &- start) {
                bit == .one ? $0 | $1 : $0 & ~$1
            }
            if bit == .one {
                let used = end % UInt.bitWidth
                _combine(at: end, length: used == 0 ? 0 : UInt.bitWidth - used) { $0 & ~$1 }
            }
        }

        @inlinable
        mutating func _gap(at index: Index<Bit>, length: Index<Bit>.Count) throws(Failure) -> Int {
            guard index <= count.map(Ordinal.init) else {
                throw Self._bounds(index: index, count: count)
            }
            let start = Int(bitPattern: index)
            let extent = _wordExtent
            let appends = start == Int(bitPattern: count)
            if appends {
                try _extend(by: length, repeating: .zero)
            } else {
                try _resize(count: _count(adding: length))
                _open(at: start, length: Int(bitPattern: length), extent: extent)
            }
            return start
        }

        @inlinable
        func _check(_ index: Index<Bit>) throws(Failure) {
            guard index < count else {
                throw Self._bounds(index: index, count: count)
            }
        }

        @inlinable
        public func get(_ index: Index<Bit>) throws(Failure) -> Bool {
            try _check(index)
            return _holds(index)
        }

        @inlinable
        public mutating func set(_ index: Index<Bit>) throws(Failure) {
            try _check(index)
            _update(index) { $0 | $1 }
        }

        @inlinable
        public mutating func clear(_ index: Index<Bit>) throws(Failure) {
            try _check(index)
            _update(index) { $0 & ~$1 }
        }

        @inlinable
        public mutating func toggle(_ index: Index<Bit>) throws(Failure) {
            try _check(index)
            _update(index) { $0 ^ $1 }
        }

        @inlinable
        public var isEmpty: Bool { count == .zero }

        @inlinable
        public var first: Bool? {
            isEmpty ? nil : _holds(.zero)
        }

        @inlinable
        public var last: Bool? {
            isEmpty ? nil : _holds(count.subtract.saturating(.one).map(Ordinal.init))
        }

        @inlinable
        public mutating func insert(_ bit: Bit, at index: Index<Bit>) throws(Failure) {
            try insert(repeating: bit, count: .one, at: index)
        }

        @inlinable
        public mutating func insert(
            repeating bit: Bit,
            count length: Index<Bit>.Count,
            at index: Index<Bit>
        ) throws(Failure) {
            guard index != count.map(Ordinal.init) else { return try _extend(by: length, repeating: bit) }
            let start = try _gap(at: index, length: length)
            if bit == .one {
                _fill(at: start, length: Int(bitPattern: length))
            }
        }

        @inlinable
        public mutating func insert(
            contentsOf other: borrowing some _BitVectorProtocol & ~Copyable,
            at index: Index<Bit>
        ) throws(Failure) {
            let start = try _gap(at: index, length: other.count)
            _place(other, at: start)
        }

        @inlinable
        public mutating func fill(
            _ range: Swift::Range<Index<Bit>>,
            with bit: Bit
        ) throws(Failure) {
            guard range.upperBound <= count.map(Ordinal.init) else {
                throw Self._bounds(index: range.upperBound, count: count)
            }
            let start = Int(bitPattern: range.lowerBound)
            let end = Int(bitPattern: range.upperBound)
            let length = end &- start
            if bit == .one {
                _fill(at: start, length: length)
            } else {
                _combine(at: start, length: length) { $0 & ~$1 }
            }
        }

        @inlinable
        public mutating func toggle(_ range: Swift::Range<Index<Bit>>) throws(Failure) {
            guard range.upperBound <= count.map(Ordinal.init) else {
                throw Self._bounds(index: range.upperBound, count: count)
            }
            let start = Int(bitPattern: range.lowerBound)
            let end = Int(bitPattern: range.upperBound)
            _combine(at: start, length: end &- start) { $0 ^ $1 }
        }

        @discardableResult
        @inlinable
        public mutating func remove(at index: Index<Bit>) throws(Failure) -> Bool {
            try _check(index)
            let value = _holds(index)
            _close(at: Int(bitPattern: index), length: 1)
            try _resize(count: count.subtract.saturating(.one))
            return value
        }

        @inlinable
        public mutating func remove(_ range: Swift::Range<Index<Bit>>) throws(Failure) {
            guard range.upperBound <= count.map(Ordinal.init) else {
                throw Self._bounds(index: range.upperBound, count: count)
            }
            let start = Int(bitPattern: range.lowerBound)
            let end = Int(bitPattern: range.upperBound)
            let length = end &- start
            _close(at: start, length: length)
            let removed = Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(bitPattern: length)))
            try _resize(count: count.subtract.saturating(removed))
        }
    }
#endif
