#if Vector
    public import Bit_Pattern
    public import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    import Ownership
    import Property
    import Tagged

    extension Bit.Vector {

        public typealias `Protocol` = _BitVectorProtocol
    }

    public protocol _BitVectorProtocol: ~Copyable {

        var count: Index<Bit>.Count { get }

        subscript(word index: Index<UInt>) -> UInt { get set }

        subscript(index: Index<Bit>) -> Bool { get set }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        var _wordExtent: Int {
            Bit.Pack<UInt>._extent(count)
        }

        @inlinable
        func _offsets(from start: Int = 0) -> Swift.Range<Int> {
            let first = start >> UInt.bitWidth.trailingZeroBitCount
            return first..<Swift.max(first, _wordExtent)
        }

        @inlinable
        func _load(_ offset: Int) -> UInt {
            self[word: Index<UInt>(_unchecked: Ordinal(UInt(bitPattern: offset)))]
        }

        @inlinable
        mutating func _store(_ word: UInt, at offset: Int) {
            self[word: Index<UInt>(_unchecked: Ordinal(UInt(bitPattern: offset)))] = word
        }

        @inlinable
        mutating func _change(_ offset: Int, _ mask: UInt, _ combine: (UInt, UInt) -> UInt) {
            Self._apply(&self[word: Index<UInt>(_unchecked: Ordinal(UInt(bitPattern: offset)))], mask, combine)
        }

        @inlinable
        static func _apply(_ word: inout UInt, _ mask: UInt, _ combine: (UInt, UInt) -> UInt) {
            word = combine(word, mask)
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        func _holds(_ index: Index<Bit>) -> Bool {
            let location = Bit.Pack<UInt>.Location(index: index)
            return _load(Int(bitPattern: location.word)) & location.mask != 0
        }

        @inlinable
        mutating func _update(_ index: Index<Bit>, _ combine: (UInt, UInt) -> UInt) {
            let location = Bit.Pack<UInt>.Location(index: index)
            let offset = Int(bitPattern: location.word)
            _store(combine(_load(offset), location.mask), at: offset)
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public subscript(index: Index<Bit>) -> Bool {
            get {
                precondition(index < count)
                return _holds(index)
            }
            set {
                precondition(index < count)
                if newValue {
                    _update(index) { $0 | $1 }
                } else {
                    _update(index) { $0 & ~$1 }
                }
            }
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public var popcount: Index<Bit>.Count {
            var total: UInt = 0
            for offset in _offsets() {
                total &+= UInt(_load(offset).nonzeroBitCount)
            }
            return Tagged<Bit, Cardinal>(_unchecked: Cardinal(total))
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        var _isClear: Bool {
            _offsets().allSatisfy { offset in _load(offset) == 0 }
        }

        @usableFromInline
        var _isSet: Bool {
            popcount == count
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        static func _clear(_ vector: inout Self) {
            for offset in vector._offsets() {
                vector._store(0, at: offset)
            }
        }

        @usableFromInline
        static func _set(_ vector: inout Self) {
            for offset in vector._offsets() {
                vector._store(~0, at: offset)
            }
            vector._trim()
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        mutating func _popFirst() -> Index<Bit>? {
            for offset in _offsets() {
                let word = _load(offset)
                if word != 0 {
                    _store(word & (word &- 1), at: offset)
                    let index = Index<Bit>(_word: offset, bit: word.trailingZeroBitCount)
                    return index < count ? index : nil
                }
            }
            return nil
        }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public var any: Bool { !_isClear }
    }

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        public var pop: Property<Bit.Vector.Pop, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Pop, Self>.Inout(&self)
            }
        }

        @inlinable
        public var `set`: Property<Bit.Vector.Set, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Set, Self>.Inout(&self)
            }
        }

        @inlinable
        public var clear: Property<Bit.Vector.Clear, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Clear, Self>.Inout(&self)
            }
        }
    }
#endif
