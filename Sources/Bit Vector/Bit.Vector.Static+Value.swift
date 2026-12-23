#if Vector
    public import Cardinal
    public import Index

    extension Bit.Vector.Static: Bit.Vector.Value {

        @inlinable
        public static func _require(_: Index<Bit>.Count, matches _: Index<Bit>.Count) {}
    }
#endif
