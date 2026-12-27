#if Vector
    public import Cardinal
    public import Index
    import Ordinal
    import Tagged

    extension Bit.Vector.Inline: Bit.Vector.Resizable {

        @inlinable
        public static func _require(
            _ left: Index<Bit>.Count,
            matches right: Index<Bit>.Count
        ) throws(Bit.Vector.Inline.Error) {
            guard left == right else { throw .mismatch(left: left, right: right) }
        }

        @inlinable
        public static func _bounds(index: Index<Bit>, count: Index<Bit>.Count) -> Bit.Vector.Inline.Error {
            .bounds(index: index, count: count)
        }

        @inlinable
        public static var _overflow: Bit.Vector.Inline.Error { .overflow }

        @inlinable
        public mutating func _resize(count newCount: Index<Bit>.Count) throws(Bit.Vector.Inline.Error) {
            guard newCount <= Self._capacity else { throw .overflow }
            _count = newCount
        }
    }
#endif
