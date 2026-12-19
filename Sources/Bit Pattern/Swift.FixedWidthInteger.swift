public import Bit
public import Index

extension Swift::FixedWidthInteger {

    @inlinable
    public func rotated(left count: Index<Bit>.Count) -> Self {
        Self(
            truncatingIfNeeded: Bit.Pattern<Magnitude>.rotated(
                Magnitude(truncatingIfNeeded: self),
                left: count
            )
        )
    }

    @inlinable
    public func rotated(right count: Index<Bit>.Count) -> Self {
        Self(
            truncatingIfNeeded: Bit.Pattern<Magnitude>.rotated(
                Magnitude(truncatingIfNeeded: self),
                right: count
            )
        )
    }
}
