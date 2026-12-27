#if Vector
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector {

        // UNFROZEN: error cases may grow
        public enum Error: Swift::Error, Sendable, Equatable {
            case bounds(index: Index<Bit>, count: Index<Bit>.Count)
        }
    }
#endif
