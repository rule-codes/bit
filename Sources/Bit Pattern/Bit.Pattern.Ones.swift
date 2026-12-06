public import Bit
public import Cardinal
public import Index
public import Ordinal
public import Tagged

extension Bit.Pattern {

    public struct Ones {
        @usableFromInline
        let word: Carrier

        @inlinable
        public init(_ word: Carrier) {
            self.word = word
        }
    }
}

extension Bit.Pattern.Ones {

    @inlinable
    public var first: Int? {
        word == 0 ? nil : word.trailingZeroBitCount
    }

    @inlinable
    public var last: Int? {
        word == 0 ? nil : Carrier.bitWidth - 1 - word.leadingZeroBitCount
    }
}

extension Bit.Pattern.Ones {

    @inlinable
    public func rank(below index: Index<Bit>) -> Index<Bit>.Count {
        let position = Int(bitPattern: index)
        guard position < Carrier.bitWidth else {
            return Index<Bit>.Count(_unchecked: Cardinal(UInt(word.nonzeroBitCount)))
        }
        let mask = Bit.Pattern<Carrier>.Mask.low(Index<Bit>.Count(_unchecked: Cardinal(UInt(position)))).underlying
        return Index<Bit>.Count(_unchecked: Cardinal(UInt((word & mask).nonzeroBitCount)))
    }
}

extension Bit.Pattern.Ones {

    @inlinable
    public func select(_ rank: Index<Bit>.Count) -> Index<Bit>? {
        var remaining = Int(bitPattern: rank)
        var w = word
        while w != 0 {
            if remaining == 0 { return Index<Bit>(_unchecked: Ordinal(UInt(w.trailingZeroBitCount))) }
            w &= w &- 1
            remaining &-= 1
        }
        return nil
    }
}

extension Bit.Pattern.Ones: Swift::Sequence {

    /// The positions of the set bits, lowest first.
    public struct Iterator: Swift::IteratorProtocol {
        @usableFromInline
        var remaining: Carrier

        @inlinable
        init(remaining: Carrier) {
            self.remaining = remaining
        }

        @inlinable
        public mutating func next() -> Int? {
            guard remaining != 0 else { return nil }
            let position = remaining.trailingZeroBitCount
            remaining &= remaining &- 1
            return position
        }
    }

    @inlinable
    public func makeIterator() -> Iterator {
        Iterator(remaining: word)
    }
}
