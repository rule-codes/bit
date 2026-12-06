extension Bit.Pattern.Ones {

    /// The positions of the set bits, lowest first.
    public struct Iterator {
        @usableFromInline
        var remaining: Carrier

        @inlinable
        init(remaining: Carrier) {
            self.remaining = remaining
        }
    }
}

extension Bit.Pattern.Ones.Iterator: Swift::IteratorProtocol {

    @inlinable
    public mutating func next() -> Int? {
        guard remaining != 0 else { return nil }
        let position = remaining.trailingZeroBitCount
        remaining &= remaining &- 1
        return position
    }
}
