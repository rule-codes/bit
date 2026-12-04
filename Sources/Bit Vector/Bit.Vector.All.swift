#if Vector
    public import Cardinal
    public import Ownership
    import Property
    import Tagged

    extension Bit.Vector {

        public enum All: Sendable {}
    }

    extension Bit.Vector.Bounded {

        @inlinable
        public var all: Property<Bit.Vector.All, Self> {
            Property(self)
        }
    }

    extension Property where Tag == Bit.Vector.All, Base == Bit.Vector.Bounded {

        @inlinable
        public var `true`: Bool {
            guard base._count > .zero else { return true }
            return base.popcount == base._count
        }

        @inlinable
        public var `false`: Bool {
            base.popcount == .zero
        }
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public var all: Property<Bit.Vector.All, Self> {
            Property(self)
        }
    }

    extension Property where Tag == Bit.Vector.All, Base == Bit.Vector.Dynamic {

        @inlinable
        public var `true`: Bool {
            guard base._count > .zero else { return true }
            return base.popcount == base._count
        }

        @inlinable
        public var `false`: Bool {
            base.popcount == .zero
        }
    }

    extension Bit.Vector.Inline {

        @inlinable
        public var all: Property<Bit.Vector.All, Self>.Inout.Typed<Bit>.Valued<wordCount> {
            mutating _read { yield.init(&self) }
        }
    }

    extension Property.Inout.Typed.Valued
    where Tag == Bit.Vector.All, Base == Bit.Vector.Inline<n>, Element == Bit {

        @inlinable
        public var `true`: Bool {
            let base = base.value
            guard base._count > .zero else { return true }
            return base.popcount == base._count
        }

        @inlinable
        public var `false`: Bool {
            base.value.popcount == .zero
        }
    }
#endif
