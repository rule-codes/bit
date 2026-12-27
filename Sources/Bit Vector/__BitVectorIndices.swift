#if Vector
    import Cardinal
    import Carrier
    import Difference
    public import Index
    public import Ordinal
    public import Tagged

    // UNFROZEN: traversal state is an implementation detail and may change
    public struct __BitVectorIndices<Base: Bit.Vector.`Protocol`> {
        @usableFromInline
        let _base: Base

        @usableFromInline
        let _bit: Bit

        @usableFromInline
        let _wordEnd: Int

        @usableFromInline
        var _wordOffset: Int

        @usableFromInline
        var _currentWord: UInt

        @inlinable
        init(_ base: Base, bit: Bit, words wordEnd: Int) {
            self._base = base
            self._bit = bit
            self._wordEnd = wordEnd
            self._wordOffset = 0
            self._currentWord = 0
            if wordEnd > 0 {
                self._currentWord = _word(0)
            }
        }
    }

    extension __BitVectorIndices: Sendable where Base: Sendable {}

    extension __BitVectorIndices {

        @usableFromInline
        func _word(_ offset: Int) -> UInt {
            let word = _base._load(offset)
            return _bit == .one ? word : ~word
        }

        @inlinable
        public var bit: Bit { _bit }
    }

    extension __BitVectorIndices {

        @inlinable
        public func first(maximum: Index<Bit>.Count) -> Index<Bit>? {
            var offset = 0
            while offset < _wordEnd {
                let word = _word(offset)
                if word != 0 {
                    let index = Index<Bit>(_word: offset, bit: word.trailingZeroBitCount)
                    return index < maximum ? index : nil
                }
                offset += 1
            }
            return nil
        }
    }

    extension __BitVectorIndices: Swift::IteratorProtocol, Iterator::Iterator.`Protocol` {

        @inlinable
        public mutating func next() -> Index<Bit>? {
            while _currentWord == 0 {
                _wordOffset += 1
                guard _wordOffset < _wordEnd else { return nil }
                _currentWord = _word(_wordOffset)
            }
            let index = Index<Bit>(_word: _wordOffset, bit: _currentWord.trailingZeroBitCount)
            _currentWord &= _currentWord &- 1
            return index < _base.count ? index : nil
        }
    }

    extension __BitVectorIndices: Swift::Sequence {

        @inlinable
        public func makeIterator() -> Self { self }
    }
#endif
