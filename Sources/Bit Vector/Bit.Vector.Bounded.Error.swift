#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    // UNFROZEN: error cases may grow
    public enum __BitVectorBoundedError: Swift::Error, Sendable, Equatable {
        case bounds(index: Index<Bit>, count: Index<Bit>.Count)
        case mismatch(left: Index<Bit>.Count, right: Index<Bit>.Count)
        case invalidCount
        case overflow
    }
#endif
