public import Bit
public import Cardinal
public import Index
public import Ordinal
public import Tagged

extension Bit {

    public enum Pattern<Carrier: FixedWidthInteger & UnsignedInteger> {}
}

extension Bit.Pattern.Mask {

    @inlinable
    public static var zero: Self { Self(0) }

    @inlinable
    public static var ones: Self { Self(~0) }

    @available(*, deprecated, renamed: "ones")
    @inlinable
    public static var allOnes: Self { ones }
}

extension Bit.Pattern.Mask {

    @inlinable
    public static func low(_ count: Index<Bit>.Count) -> Self {
        let n = Int(bitPattern: count)
        if n == 0 { return Self(0) }
        if n >= Carrier.bitWidth { return Self(~0) }
        return Self((Carrier(1) &<< n) &- 1)
    }

    @available(*, deprecated, message: "rewrite: low(Index<Bit>.Count(UInt($0)))")
    @inlinable
    public static func lowBits(_ n: Int) -> Self {
        low(Index<Bit>.Count(UInt(n)))
    }

    @inlinable
    public static func high(_ count: Index<Bit>.Count) -> Self {
        let n = Int(bitPattern: count)
        if n == 0 { return Self(0) }
        if n >= Carrier.bitWidth { return Self(~0) }
        return Self(~((Carrier(1) &<< (Carrier.bitWidth - n)) &- 1))
    }

    @available(*, deprecated, message: "rewrite: high(Index<Bit>.Count(UInt($0)))")
    @inlinable
    public static func highBits(_ n: Int) -> Self {
        high(Index<Bit>.Count(UInt(n)))
    }

    @inlinable
    public static func bit(_ index: Index<Bit>) -> Self {
        let position = Int(bitPattern: index)
        precondition(position < Carrier.bitWidth, "Bit position out of bounds")
        return Self(Carrier(1) &<< position)
    }

    @available(*, deprecated, message: "rewrite: bit(Index<Bit>(Ordinal(UInt($0))))")
    @inlinable
    @_disfavoredOverload
    public static func bit(_ position: Int) -> Self {
        bit(Index<Bit>(Ordinal(UInt(position))))
    }
}

extension Bit.Pattern.Mask {

    @inlinable
    public static func & (lhs: Self, rhs: Self) -> Self {
        Self(lhs.underlying & rhs.underlying)
    }

    @inlinable
    public static func | (lhs: Self, rhs: Self) -> Self {
        Self(lhs.underlying | rhs.underlying)
    }

    @inlinable
    public static func ^ (lhs: Self, rhs: Self) -> Self {
        Self(lhs.underlying ^ rhs.underlying)
    }

    @inlinable
    public static prefix func ~ (mask: Self) -> Self {
        Self(~mask.underlying)
    }
}

extension Bit.Pattern.Mask {

    @inlinable
    public func contains(_ other: Self) -> Bool {
        (underlying & other.underlying) == other.underlying
    }

    @inlinable
    public func intersects(_ other: Self) -> Bool {
        (underlying & other.underlying) != 0
    }

    @inlinable
    public var popcount: Int {
        underlying.nonzeroBitCount
    }

    @inlinable
    public var isEmpty: Bool {
        underlying == 0
    }
}

extension Bit.Pattern {

    @inlinable
    public static func rotated<Count: BinaryInteger>(_ word: Carrier, left count: Count) -> Carrier {
        let remainder = Count(exactly: Carrier.bitWidth).map { Int(count % $0) } ?? Int(count)
        let shift = remainder < 0 ? remainder + Carrier.bitWidth : remainder
        guard shift != 0 else { return word }
        return (word << shift) | (word >> (Carrier.bitWidth - shift))
    }

    @available(*, deprecated, renamed: "rotated(_:left:)")
    @inlinable
    public static func rotatedLeft(_ word: Carrier, by count: Int) -> Carrier {
        rotated(word, left: count)
    }

    @inlinable
    public static func rotated<Count: BinaryInteger>(_ word: Carrier, right count: Count) -> Carrier {
        let remainder = Count(exactly: Carrier.bitWidth).map { Int(count % $0) } ?? Int(count)
        let shift = remainder < 0 ? remainder + Carrier.bitWidth : remainder
        guard shift != 0 else { return word }
        return (word >> shift) | (word << (Carrier.bitWidth - shift))
    }

    @available(*, deprecated, renamed: "rotated(_:right:)")
    @inlinable
    public static func rotatedRight(_ word: Carrier, by count: Int) -> Carrier {
        rotated(word, right: count)
    }
}
