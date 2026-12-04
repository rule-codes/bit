public import Bit

extension Swift::FixedWidthInteger {

    @inlinable
    public func rotated<Count: BinaryInteger>(left count: Count) -> Self {
        Self(
            truncatingIfNeeded: Bit.Pattern<Magnitude>.rotated(
                Magnitude(truncatingIfNeeded: self),
                left: count
            )
        )
    }

    @inlinable
    public func rotated<Count: BinaryInteger>(right count: Count) -> Self {
        Self(
            truncatingIfNeeded: Bit.Pattern<Magnitude>.rotated(
                Magnitude(truncatingIfNeeded: self),
                right: count
            )
        )
    }
}
