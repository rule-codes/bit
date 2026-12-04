#if Vector
    import Carrier
    public import Index
    import Ordinal
    public import Ownership
    import Property
    import Tagged

    extension Bit.Vector {

        public enum Toggle: Sendable {}
    }

    extension Bit.Vector.Dynamic {

        @inlinable
        public var toggle: Property<Bit.Vector.Toggle, Self>.Inout {
            mutating _read {
                yield Property<Bit.Vector.Toggle, Self>.Inout(&self)
            }
            mutating _modify {
                var accessor = Property<Bit.Vector.Toggle, Self>.Inout(&self)
                yield &accessor
            }
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Toggle, Base == Bit.Vector.Dynamic {

        @inlinable
        public mutating func returning(_ index: Index<Bit>) throws(Bit.Vector.Dynamic.Error) -> Bool {
            try base.value.toggle(index)
            return try base.value.get(index)
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Set, Base == Bit.Vector.Dynamic {

        @inlinable
        public mutating func returning(_ index: Index<Bit>) throws(Bit.Vector.Dynamic.Error) -> Bool {
            let previous = try base.value.get(index)
            try base.value.set(index)
            return previous
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Clear, Base == Bit.Vector.Dynamic {

        @inlinable
        public mutating func returning(_ index: Index<Bit>) throws(Bit.Vector.Dynamic.Error) -> Bool {
            let previous = try base.value.get(index)
            try base.value.clear(index)
            return previous
        }
    }

    extension Bit.Vector.Dynamic {

        @available(*, deprecated, renamed: "Bit.Vector.Toggle")
        public typealias Toggle = Bit.Vector.Toggle
    }
#endif
