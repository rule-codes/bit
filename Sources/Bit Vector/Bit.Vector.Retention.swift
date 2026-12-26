#if Vector
    extension Bit.Vector {

        @frozen
        public enum Retention: Hashable {
            case kept
            case released
        }
    }
#endif
