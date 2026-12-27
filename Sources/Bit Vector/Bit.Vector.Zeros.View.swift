#if Vector
    import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Tagged

    extension Bit.Vector.Zeros {

        // UNFROZEN: traversal state is an implementation detail and may change
        @safe
        public struct View: Copyable, ~Escapable {
            @usableFromInline
            var _words: UnsafeMutableBufferPointer<UInt>.Iterator

            @usableFromInline
            let _capacity: Index<Bit>.Count

            @usableFromInline
            var _offset: Int

            @usableFromInline
            var _currentWord: UInt

            @inlinable
            @_lifetime(borrow vector)
            package init(vector: borrowing Bit.Vector) {
                unsafe self._words = vector._words.makeIterator()
                self._capacity = vector.capacity
                self._offset = -1
                self._currentWord = 0
            }
        }
    }

    extension Bit.Vector.Zeros.View: Iterator::Iterator.`Protocol` {

        @inlinable
        public mutating func next() -> Index<Bit>? {
            while _currentWord == 0 {
                guard let word = unsafe _words.next() else { return nil }
                _offset += 1
                _currentWord = ~word
            }
            let index = Index<Bit>(_word: _offset, bit: _currentWord.trailingZeroBitCount)
            _currentWord &= _currentWord &- 1
            return index < _capacity ? index : nil
        }
    }
#endif
