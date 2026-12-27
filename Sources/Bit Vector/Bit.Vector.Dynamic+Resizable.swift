#if Vector
    public import Cardinal
    public import Index
    import Ordinal
    import Tagged

    extension Bit.Vector.Dynamic: Bit.Vector.Resizable {

        @inlinable
        public static func _require(
            _ left: Index<Bit>.Count,
            matches right: Index<Bit>.Count
        ) throws(Bit.Vector.Dynamic.Error) {
            guard left == right else { throw .mismatch(left: left, right: right) }
        }

        @inlinable
        public static func _bounds(index: Index<Bit>, count: Index<Bit>.Count) -> Bit.Vector.Dynamic.Error {
            .bounds(index: index, count: count)
        }

        @inlinable
        public static var _overflow: Bit.Vector.Dynamic.Error { .overflow }

        @inlinable
        public mutating func _resize(count newCount: Index<Bit>.Count) throws(Bit.Vector.Dynamic.Error) {
            _count = newCount
            _fit()
        }

        @inlinable
        public mutating func _grow(
            to newCount: Index<Bit>.Count,
            padding: UInt
        ) throws(Bit.Vector.Dynamic.Error) {
            _fit()
            _count = newCount
            _fit(padding: padding)
        }

        @inlinable
        mutating func _fit(padding: UInt = 0) {
            let missing = _wordExtent &- _storage.count
            if missing > 0 {
                _storage.append(contentsOf: repeatElement(padding, count: missing))
            } else {
                _storage.removeLast(0 &- missing)
            }
        }
    }
#endif
