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
            let needed = Int(bitPattern: Bit.Pack<UInt>(count: newCount).words.count)
            if needed > _storage.count {
                _storage.append(contentsOf: repeatElement(0, count: needed - _storage.count))
            } else {
                _storage.removeLast(_storage.count - needed)
            }
            _count = newCount
        }

        @inlinable
        public mutating func _grow(
            to newCount: Index<Bit>.Count,
            padding: UInt
        ) throws(Bit.Vector.Dynamic.Error) {
            let needed = Int(bitPattern: Bit.Pack<UInt>(count: newCount).words.count)
            if needed > _storage.count {
                _storage.append(contentsOf: repeatElement(padding, count: needed - _storage.count))
            }
            _count = newCount
        }
    }
#endif
