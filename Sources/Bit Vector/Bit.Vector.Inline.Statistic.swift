#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Ownership
    import Property
    public import Tagged

    extension Bit.Vector.Inline {

        @frozen public enum Statistic: Sendable {}
    }

    extension Bit.Vector.Inline.Statistic {

        public typealias View = Property<Self, Bit.Vector.Inline<wordCount>>.Inout.Typed<Bit>.Valued<
            wordCount
        >
    }

    extension Bit.Vector.Inline {

        @inlinable
        public var statistic: Statistic.View {
            @_lifetime(&self)
            mutating _read { yield.init(&self) }
        }
    }

    extension Property.Inout.Typed.Valued
    where Tag == Bit.Vector.Inline<n>.Statistic, Base == Bit.Vector.Inline<n>, Element == Bit {

        @inlinable
        public var `true`: Index<Bit>.Count { base.value.popcount }

        @inlinable
        public var `false`: Index<Bit>.Count {
            base.value._count.subtract.saturating(base.value.popcount)
        }
    }
#endif
