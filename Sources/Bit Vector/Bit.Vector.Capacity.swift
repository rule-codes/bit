#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Ownership
    import Property
    public import Tagged

    extension Bit.Vector {

        public enum Capacity: Sendable {}
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public var capacity: Property<Bit.Vector.Capacity, Self> {
            Property(self)
        }
    }

    extension Property where Tag == Bit.Vector.Capacity, Base == Bit.Vector.Bounded {

        @inlinable
        public var maximum: Index<Bit>.Count { base._capacity }

        @inlinable
        public var remaining: Index<Bit>.Count { base._capacity.subtract.saturating(base._count) }
    }

    extension Bit.Vector.Inline {

        @inlinable
        public var capacity: Property<Bit.Vector.Capacity, Self>.Inout.Typed<Bit>.Valued<wordCount> {
            mutating _read { yield.init(&self) }
        }
    }

    extension Property.Inout.Typed.Valued
    where Tag == Bit.Vector.Capacity, Base == Bit.Vector.Inline<n>, Element == Bit {

        @inlinable
        public var maximum: Index<Bit>.Count { Bit.Vector.Inline<n>._capacity }

        @inlinable
        public var remaining: Index<Bit>.Count {
            let count = base.value._count
            return Bit.Vector.Inline<n>._capacity.subtract.saturating(count)
        }
    }

    extension Bit.Vector.Bounded {

        @available(*, deprecated, renamed: "Bit.Vector.Capacity")
        public typealias Capacity = Bit.Vector.Capacity
    }

    extension Bit.Vector.Inline {

        @available(*, deprecated, renamed: "Bit.Vector.Capacity")
        public typealias Capacity = Bit.Vector.Capacity
    }
#endif
