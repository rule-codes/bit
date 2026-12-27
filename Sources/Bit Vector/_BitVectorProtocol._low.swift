#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension _BitVectorProtocol where Self: ~Copyable {

        @inlinable
        static func _low(_ length: Int) -> UInt {
            guard length > 0 else { return 0 }
            guard length < UInt.bitWidth else { return ~0 }
            return (1 &<< length) &- 1
        }

        @inlinable
        var _length: Int {
            Int(clamping: count)
        }

        @inlinable
        func _bits(at position: Int, extent: Int) -> UInt {
            let first = position >> UInt.bitWidth.trailingZeroBitCount
            let next = first &+ 1
            let offset = position & (UInt.bitWidth - 1)
            var bits: UInt = 0
            if first >= 0 && first < extent {
                bits = _load(first) >> offset
            }
            if offset != 0 && next >= 0 && next < extent {
                bits |= _load(next) << (UInt.bitWidth - offset)
            }
            return bits
        }

        @inlinable
        mutating func _trim() {
            let used = _length & (UInt.bitWidth - 1)
            guard used != 0 else { return }
            let last = _wordExtent &- 1
            _change(last, Self._low(used)) { $0 & $1 }
        }

        @inlinable
        mutating func _merge(
            _ other: borrowing some _BitVectorProtocol & ~Copyable,
            _ combine: (UInt, UInt) -> UInt
        ) {
            for offset in _offsets() {
                _store(combine(_load(offset), other._load(offset)), at: offset)
            }
        }

        @inlinable
        mutating func _complement() {
            for offset in _offsets() {
                _change(offset, ~0) { $0 ^ $1 }
            }
            _trim()
        }

        @inlinable
        mutating func _shiftUp(by distance: Index<Bit>.Count) {
            let extent = _wordExtent
            let shift = Swift.min(Int(clamping: distance), _length)
            for offset in _offsets().reversed() {
                _store(_bits(at: offset &* UInt.bitWidth &- shift, extent: extent), at: offset)
            }
            _trim()
        }

        @inlinable
        mutating func _shiftDown(by distance: Index<Bit>.Count) {
            let extent = _wordExtent
            let shift = Swift.min(Int(clamping: distance), _length)
            for offset in _offsets() {
                _store(_bits(at: offset &* UInt.bitWidth &+ shift, extent: extent), at: offset)
            }
        }

        @inlinable
        mutating func _close(at start: Int, length: Int) {
            let extent = _wordExtent
            for offset in _offsets(from: start) {
                let base = offset &* UInt.bitWidth
                let kept = Self._low(start &- base)
                let moved = _bits(at: base &+ length, extent: extent)
                _store((_load(offset) & kept) | (moved & ~kept), at: offset)
            }
        }

        @inlinable
        mutating func _open(at start: Int, length: Int, extent: Int) {
            for offset in _offsets(from: start).reversed() {
                let base = offset &* UInt.bitWidth
                let kept = _load(offset) & Self._low(start &- base)
                let moved = _bits(at: base &- length, extent: extent) & ~Self._low(start &+ length &- base)
                _store(kept | moved, at: offset)
            }
        }

        @inlinable
        mutating func _place(_ other: borrowing some _BitVectorProtocol & ~Copyable, at start: Int) {
            let extent = other._wordExtent
            for offset in _offsets(from: start) {
                let bits = other._bits(at: offset &* UInt.bitWidth &- start, extent: extent)
                _change(offset, bits) { $0 | $1 }
            }
        }

        @inlinable
        mutating func _fill(at start: Int, length: Int) {
            _combine(at: start, length: length) { $0 | $1 }
        }

        @inlinable
        mutating func _combine(at start: Int, length: Int, _ combine: (UInt, UInt) -> UInt) {
            guard length > 0 else { return }
            let last = start &+ length &- 1
            let head: UInt = ~0 &<< (start & (UInt.bitWidth - 1))
            let tail: UInt = ~0 &>> (~last & (UInt.bitWidth - 1))
            let end = last >> UInt.bitWidth.trailingZeroBitCount
            var offset = start >> UInt.bitWidth.trailingZeroBitCount
            guard offset < end else { return _change(end, head & tail, combine) }
            _change(offset, head, combine)
            offset &+= 1
            while offset < end {
                _store(combine(_load(offset), ~0), at: offset)
                offset &+= 1
            }
            _change(end, tail, combine)
        }

        @inlinable
        mutating func _combine(
            _ range: Swift.Range<Index<Bit>>,
            _ combine: (UInt, UInt) -> UInt
        ) throws(Bit.Vector.Error) {
            guard !range.isEmpty else { return }
            guard range.upperBound <= count.map(Ordinal.init) else {
                throw .bounds(index: range.upperBound, count: count)
            }
            let start = Int(bitPattern: range.lowerBound)
            _combine(at: start, length: Int(bitPattern: range.upperBound) &- start, combine)
        }
    }
#endif
