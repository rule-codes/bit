#if Vector
    extension Bit.Vector {

        @frozen
        public enum Retention: Sendable, Hashable {
            case kept
            case released
        }
    }
#endif
