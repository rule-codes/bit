public import Bit
public import Cardinal
public import Index
public import Ordinal
public import Tagged

extension Bit.Pattern {

    public struct Zeros {
        @usableFromInline
        let word: Carrier

        @inlinable
        public init(_ word: Carrier) {
            self.word = word
        }
    }
}

extension Bit.Pattern.Zeros {

    @inlinable
    public var first: Int? {
        Bit.Pattern<Carrier>.Ones(~word).first
    }

    @inlinable
    public var last: Int? {
        Bit.Pattern<Carrier>.Ones(~word).last
    }
}

extension Bit.Pattern.Zeros {

    @inlinable
    public func rank(below index: Index<Bit>) -> Index<Bit>.Count {
        let bound = Swift::min(Int(bitPattern: index), Carrier.bitWidth)
        let ones = Bit.Pattern<Carrier>.Ones(word).rank(
            below: Index<Bit>(_unchecked: Ordinal(UInt(bound)))
        )
        return Index<Bit>.Count(_unchecked: Cardinal(UInt(bound - Int(bitPattern: ones))))
    }
}

extension Bit.Pattern.Zeros {

    @inlinable
    public func select(_ rank: Index<Bit>.Count) -> Index<Bit>? {
        Bit.Pattern<Carrier>.Ones(~word).select(rank)
    }
}

extension Bit.Pattern.Zeros: Swift::Sequence {

    /// The positions of the clear bits, lowest first.
    @inlinable
    public func makeIterator() -> Bit.Pattern<Carrier>.Ones.Iterator {
        Bit.Pattern<Carrier>.Ones(~word).makeIterator()
    }
}
