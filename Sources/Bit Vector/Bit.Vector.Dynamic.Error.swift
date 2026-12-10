#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    @frozen public enum __BitVectorDynamicError: Swift::Error, Sendable, Equatable {
        case bounds(index: Index<Bit>, count: Index<Bit>.Count)
        case invalidCount
    }
#endif
