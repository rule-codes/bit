#if Vector
    extension Bit.Vector {

        /// What `removeAll(capacity:)` does with the storage: `.kept` keeps the words allocated,
        /// `.released` frees them.
        public enum Retention: Sendable, Hashable {
            case kept
            case released
        }
    }
#endif
