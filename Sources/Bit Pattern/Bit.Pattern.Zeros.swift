public import Bit
import Cardinal
public import Index
public import Ordinal
public import Tagged

extension Bit.Pattern {

    @frozen public struct Zeros {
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
        Bit.Pattern<Carrier>.Ones(~word).rank(below: index)
    }
}

extension Bit.Pattern.Zeros {

    @inlinable
    public func select(_ rank: Index<Bit>.Count) -> Index<Bit>? {
        Bit.Pattern<Carrier>.Ones(~word).select(rank)
    }
}

extension Bit.Pattern.Zeros: Swift::Sequence {

    @inlinable
    public func makeIterator() -> Bit.Pattern<Carrier>.Ones.Iterator {
        Bit.Pattern<Carrier>.Ones(~word).makeIterator()
    }
}

extension Bit.Pattern.Zeros: Swift.Sendable where Carrier: Swift.Sendable {}
extension Bit.Pattern.Zeros: Swift.Equatable where Carrier: Swift.Equatable {}
extension Bit.Pattern.Zeros: Swift.Hashable where Carrier: Swift.Hashable {}
