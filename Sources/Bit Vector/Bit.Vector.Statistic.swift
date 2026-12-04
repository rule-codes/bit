#if Vector
    public import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    public import Ownership
    import Property
    public import Tagged

    extension Bit.Vector {

        public enum Statistic: Sendable {}
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public var statistic: Property<Bit.Vector.Statistic, Self> {
            Property(self)
        }
    }

    extension Property where Tag == Bit.Vector.Statistic, Base == Bit.Vector.Bounded {

        @inlinable
        public var `true`: Index<Bit>.Count { base.popcount }

        @inlinable
        public var `false`: Index<Bit>.Count { base._count.subtract.saturating(base.popcount) }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public var statistic: Property<Bit.Vector.Statistic, Self> {
            Property(self)
        }
    }

    extension Property where Tag == Bit.Vector.Statistic, Base == Bit.Vector.Dynamic {

        @inlinable
        public var `true`: Index<Bit>.Count { base.popcount }

        @inlinable
        public var `false`: Index<Bit>.Count { base._count.subtract.saturating(base.popcount) }
    }

    extension Bit.Vector.Inline {

        @inlinable
        public var statistic: Property<Bit.Vector.Statistic, Self>.Inout.Typed<Bit>.Valued<wordCount> {
            mutating _read { yield.init(&self) }
        }
    }

    extension Property.Inout.Typed.Valued
    where Tag == Bit.Vector.Statistic, Base == Bit.Vector.Inline<n>, Element == Bit {

        @inlinable
        public var `true`: Index<Bit>.Count { base.value.popcount }

        @inlinable
        public var `false`: Index<Bit>.Count {
            base.value._count.subtract.saturating(base.value.popcount)
        }
    }

    extension Bit.Vector.Bounded {

        @available(*, deprecated, renamed: "Bit.Vector.Statistic")
        public typealias Statistic = Bit.Vector.Statistic
    }

    extension Bit.Vector.Dynamic {

        @available(*, deprecated, renamed: "Bit.Vector.Statistic")
        public typealias Statistic = Bit.Vector.Statistic
    }

    extension Bit.Vector.Inline {

        @available(*, deprecated, renamed: "Bit.Vector.Statistic")
        public typealias Statistic = Bit.Vector.Statistic
    }
#endif
