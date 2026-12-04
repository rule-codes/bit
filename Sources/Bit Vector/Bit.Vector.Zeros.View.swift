#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Tagged

    extension Bit.Vector.Zeros {

        @safe
        public struct View: Copyable, ~Escapable {
            @usableFromInline
            let _words: UnsafeMutablePointer<UInt>

            @usableFromInline
            let _wordCount: Tagged<UInt, Cardinal>

            @usableFromInline
            let _capacity: Index<Bit>.Count

            @usableFromInline
            var _wordIndex: Tagged<UInt, Ordinal>

            @usableFromInline
            var _currentWord: UInt

            @inlinable
            @_lifetime(borrow vector)
            package init(vector: borrowing Bit.Vector) {
                unsafe self._words = vector._words
                self._wordCount = vector._wordCount
                self._capacity = vector.capacity
                self._wordIndex = Tagged(_unchecked: Ordinal(UInt.zero))
                if vector._wordCount.underlying.rawValue > 0 {
                    unsafe self._currentWord = ~vector._words[self._wordIndex]
                } else {
                    self._currentWord = 0
                }
            }
        }
    }

    extension Bit.Vector.Zeros.View: Iterator::Iterator.`Protocol` {

        @inlinable
        public mutating func next() -> Index<Bit>? {

            while _currentWord == 0 {
                let (rawNext, overflow) =
                    _wordIndex.underlying.rawValue.addingReportingOverflow(1)
                guard !overflow else { return nil }
                let next = Tagged<UInt, Ordinal>(_unchecked: Ordinal(rawNext))
                guard rawNext < _wordCount.underlying.rawValue else { return nil }
                _wordIndex = next
                unsafe _currentWord = ~_words[_wordIndex]
            }

            let bitPosition = _currentWord.trailingZeroBitCount
            _currentWord &= _currentWord &- 1

            let wordAsCount = Tagged<UInt, Cardinal>(
                _unchecked: Cardinal(_wordIndex.underlying)
            )
            let baseBitCount = wordAsCount * .width
            let globalIndex =
                baseBitCount.map(Ordinal.init)
                + Tagged<Bit, Cardinal>(
                    _unchecked: Cardinal(UInt(bitPosition))
                )

            guard globalIndex < _capacity else { return nil }
            return globalIndex
        }
    }

    extension Bit.Vector.Zeros.View {

        @available(*, deprecated, renamed: "Bit.Vector.Zeros.View")
        public typealias ElementIterator = Bit.Vector.Zeros.View
    }
#endif
