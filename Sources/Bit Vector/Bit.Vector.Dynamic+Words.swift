#if Vector
    public import Cardinal
    import Carrier
    public import Index
    import Ordinal
    public import Tagged

    extension Bit.Vector.Dynamic {

        @inlinable
        public init(words: some Swift::Sequence<UInt>, count: Index<Bit>.Count) {
            let needed = Int(bitPattern: Bit.Pack<UInt>(count: count).words.count)
            var storage = ContiguousArray(words.prefix(needed))
            if storage.count < needed {
                storage.append(contentsOf: repeatElement(0, count: needed - storage.count))
            }
            self._storage = storage
            self._count = count
            _trim()
        }

        @inlinable
        public var words: ContiguousArray<UInt> { _storage }

        @inlinable
        public var capacity: Index<Bit>.Count {
            Tagged<Bit, Cardinal>(_unchecked: Cardinal(UInt(_storage.capacity * UInt.bitWidth)))
        }

        @inlinable
        public mutating func reserve(minimum: Index<Bit>.Count) {
            _storage.reserveCapacity(Int(bitPattern: Bit.Pack<UInt>(count: minimum).words.count))
        }
    }
#endif
