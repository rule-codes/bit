extension Swift::Bool {

    @inlinable
    public init(_ bit: Bit) {
        self = bit == .one
    }
}
