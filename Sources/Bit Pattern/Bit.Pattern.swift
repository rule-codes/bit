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
}

extension Bit.Pattern.Mask {

    @inlinable
    public static func low(_ count: Index<Bit>.Count) -> Self {
        let n = Int(bitPattern: count)
        if n == 0 { return Self(0) }
        if n >= Carrier.bitWidth { return Self(~0) }
        return Self((Carrier(1) &<< n) &- 1)
    }

    @inlinable
    public static func high(_ count: Index<Bit>.Count) -> Self {
        let n = Int(bitPattern: count)
        if n == 0 { return Self(0) }
        if n >= Carrier.bitWidth { return Self(~0) }
        return Self(~((Carrier(1) &<< (Carrier.bitWidth - n)) &- 1))
    }

    @inlinable
    public static func bit(_ index: Index<Bit>) -> Self {
        let position = Int(bitPattern: index)
        precondition(position < Carrier.bitWidth, "Bit position out of bounds")
        return Self(Carrier(1) &<< position)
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
    public static func &= (lhs: inout Self, rhs: Self) {
        lhs = lhs & rhs
    }

    @inlinable
    public static func |= (lhs: inout Self, rhs: Self) {
        lhs = lhs | rhs
    }

    @inlinable
    public static func ^= (lhs: inout Self, rhs: Self) {
        lhs = lhs ^ rhs
    }
}

extension Bit.Pattern.Mask {

    @inlinable
    public static func << (lhs: Self, rhs: Index<Bit>.Count) -> Self {
        let n = UInt(rhs)
        guard n < UInt(Carrier.bitWidth) else { return Self(0) }
        return Self(lhs.underlying &<< Int(n))
    }

    @inlinable
    public static func >> (lhs: Self, rhs: Index<Bit>.Count) -> Self {
        let n = UInt(rhs)
        guard n < UInt(Carrier.bitWidth) else { return Self(0) }
        return Self(lhs.underlying &>> Int(n))
    }

    @inlinable
    public static func <<= (lhs: inout Self, rhs: Index<Bit>.Count) {
        lhs = lhs << rhs
    }

    @inlinable
    public static func >>= (lhs: inout Self, rhs: Index<Bit>.Count) {
        lhs = lhs >> rhs
    }
}

extension Bit.Pattern.Mask {

    @inlinable
    public func rotated(left count: Index<Bit>.Count) -> Self {
        Self(Bit.Pattern.rotated(underlying, left: count))
    }

    @inlinable
    public func rotated(right count: Index<Bit>.Count) -> Self {
        Self(Bit.Pattern.rotated(underlying, right: count))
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
    public static func rotated(_ word: Carrier, left count: Index<Bit>.Count) -> Carrier {
        let shift = Int(UInt(count) % UInt(Carrier.bitWidth))
        guard shift != 0 else { return word }
        return (word &<< shift) | (word &>> (Carrier.bitWidth - shift))
    }

    @inlinable
    public static func rotated(_ word: Carrier, right count: Index<Bit>.Count) -> Carrier {
        let shift = Int(UInt(count) % UInt(Carrier.bitWidth))
        guard shift != 0 else { return word }
        return (word &>> shift) | (word &<< (Carrier.bitWidth - shift))
    }
}
