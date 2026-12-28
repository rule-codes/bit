#if Vector
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector {

        // UNFROZEN: error cases may grow
        public enum Error: Swift::Error, Equatable {
            case bounds(index: Index<Bit>, count: Index<Bit>.Count)
        }
    }

    extension Bit.Vector.Error: Swift.Hashable {}
#endif
