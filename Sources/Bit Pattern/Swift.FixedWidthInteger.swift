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

    @available(*, deprecated, renamed: "rotated(left:)")
    @inlinable
    public func rotatedLeft(by count: Int) -> Self {
        rotated(left: count)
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

    @available(*, deprecated, renamed: "rotated(right:)")
    @inlinable
    public func rotatedRight(by count: Int) -> Self {
        rotated(right: count)
    }
}
