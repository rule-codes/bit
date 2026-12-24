#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension _BitVectorProtocol where Self: ~Copyable {

        @usableFromInline
        static func _low(_ length: Int) -> UInt {
            guard length > 0 else { return 0 }
            guard length < UInt.bitWidth else { return ~0 }
            return (1 &<< length) &- 1
        }

        @usableFromInline
        var _length: Int {
            Int(bitPattern: count)
        }

        @usableFromInline
        func _bits(at position: Int, extent: Int) -> UInt {
            let first = position >> UInt.bitWidth.trailingZeroBitCount
            let offset = position & (UInt.bitWidth - 1)
            var bits: UInt = 0
            if first >= 0 && first < extent {
                bits = self[word: Self._word(first)] >> offset
            }
            if offset != 0 && first + 1 >= 0 && first + 1 < extent {
                bits |= self[word: Self._word(first + 1)] << (UInt.bitWidth - offset)
            }
            return bits
        }

        @usableFromInline
        mutating func _trim() {
            let used = _length & (UInt.bitWidth - 1)
            guard used != 0 else { return }
            let last = Self._word(_wordExtent - 1)
            self[word: last] = self[word: last] & Self._low(used)
        }

        @usableFromInline
        mutating func _merge(
            _ other: borrowing some _BitVectorProtocol & ~Copyable,
            _ combine: (UInt, UInt) -> UInt
        ) {
            for offset in 0..<_wordExtent {
                self[word: Self._word(offset)] = combine(
                    self[word: Self._word(offset)],
                    other[word: Self._word(offset)]
                )
            }
        }

        @usableFromInline
        mutating func _complement() {
            for offset in 0..<_wordExtent {
                self[word: Self._word(offset)] = ~self[word: Self._word(offset)]
            }
            _trim()
        }

        @usableFromInline
        mutating func _shiftUp(by distance: Index<Bit>.Count) {
            let extent = _wordExtent
            let shift = Swift.min(Int(clamping: distance), _length)
            for offset in (0..<extent).reversed() {
                self[word: Self._word(offset)] = _bits(at: offset * UInt.bitWidth - shift, extent: extent)
            }
            _trim()
        }

        @usableFromInline
        mutating func _shiftDown(by distance: Index<Bit>.Count) {
            let extent = _wordExtent
            let shift = Swift.min(Int(clamping: distance), _length)
            for offset in 0..<extent {
                self[word: Self._word(offset)] = _bits(at: offset * UInt.bitWidth + shift, extent: extent)
            }
        }

        @usableFromInline
        mutating func _close(at start: Int, length: Int) {
            let extent = _wordExtent
            for offset in (start / UInt.bitWidth)..<Swift.max(extent, start / UInt.bitWidth) {
                let kept = Self._low(start - offset * UInt.bitWidth)
                let moved = _bits(at: offset * UInt.bitWidth + length, extent: extent)
                self[word: Self._word(offset)] = (self[word: Self._word(offset)] & kept) | (moved & ~kept)
            }
        }

        @usableFromInline
        mutating func _open(at start: Int, length: Int, extent: Int) {
            for offset in ((start / UInt.bitWidth)..<Swift.max(_wordExtent, start / UInt.bitWidth)).reversed() {
                let base = offset * UInt.bitWidth
                let kept = self[word: Self._word(offset)] & Self._low(start - base)
                let moved = _bits(at: base - length, extent: extent) & ~Self._low(start + length - base)
                self[word: Self._word(offset)] = kept | moved
            }
        }

        @usableFromInline
        mutating func _place(_ other: borrowing some _BitVectorProtocol & ~Copyable, at start: Int) {
            let extent = other._wordExtent
            for offset in (start / UInt.bitWidth)..<Swift.max(_wordExtent, start / UInt.bitWidth) {
                let bits = other._bits(at: offset * UInt.bitWidth - start, extent: extent)
                self[word: Self._word(offset)] = self[word: Self._word(offset)] | bits
            }
        }

        @usableFromInline
        mutating func _fill(at start: Int, length: Int) {
            _combine(at: start, length: length) { $0 | $1 }
        }

        @usableFromInline
        mutating func _combine(at start: Int, length: Int, _ combine: (UInt, UInt) -> UInt) {
            guard length > 0 else { return }
            let end = start + length
            for offset in (start / UInt.bitWidth)...((end - 1) / UInt.bitWidth) {
                let base = offset * UInt.bitWidth
                let mask = Self._low(end - base) & ~Self._low(start - base)
                self[word: Self._word(offset)] = combine(self[word: Self._word(offset)], mask)
            }
        }
    }
#endif
