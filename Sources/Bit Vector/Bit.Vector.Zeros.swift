#if Vector
    extension Bit.Vector {

        @frozen public enum Zeros: Sendable {}
    }

    extension Bit.Vector.Zeros {

        public typealias Bounded = __BitVectorIndices<Bit.Vector.Bounded>

        public typealias Static<let wordCount: Int> = __BitVectorIndices<Bit.Vector.Static<wordCount>>

        public typealias Inline<let wordCount: Int> = __BitVectorIndices<Bit.Vector.Inline<wordCount>>
    }
#endif
