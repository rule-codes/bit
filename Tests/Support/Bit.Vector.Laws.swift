#if Vector
    public import Bit_Vector

    extension Bit.Vector {

        public enum Laws {}
    }

    extension Bit.Vector.Laws {

        private static func bits<Value: Bit.Vector.`Protocol` & ~Copyable>(_ vector: borrowing Value) -> [Bool] {
            var bits: [Bool] = []
            var index = Index<Bit>.zero
            while index < vector.count.map(Ordinal.init) {
                bits.append(vector[index])
                index = index.successor.saturating()
            }
            return bits
        }

        public static func addressing<Value: Bit.Vector.`Protocol` & ~Copyable>(
            _ vector: inout Value,
            at index: Index<Bit>
        ) -> Bool {
            let location = Bit.Pack<UInt>.Location(index: index)
            let count = vector.count
            let before = vector[index]
            vector[index] = true
            let set = vector[index] && vector[word: location.word] & location.mask != 0
            vector[index] = false
            let cleared = !vector[index] && vector[word: location.word] & location.mask == 0
            vector[word: location.word] |= location.mask
            let written = vector[index]
            vector[index] = before
            return set && cleared && written && vector.count == count
        }

        public static func combining<Value: Bit.Vector.Value>(
            _ left: Value,
            _ right: Value
        ) throws(Value.Failure) -> Bool {
            let first = bits(left)
            let second = bits(right)
            let both = bits(try left & right)
            let either = bits(try left | right)
            let one = bits(try left ^ right)
            let neither = bits(~left)
            let pairs = zip(first, second)
            return both == pairs.map { $0 && $1 }
                && either == pairs.map { $0 || $1 }
                && one == pairs.map { $0 != $1 }
                && neither == first.map { !$0 }
        }

        public static func resizing<Value: Bit.Vector.Resizable>(
            _ vector: inout Value,
            inserting bit: Bit,
            at index: Index<Bit>
        ) throws(Value.Failure) -> Bool {
            let before = bits(vector)
            var expected = before
            expected.insert(bit == .one, at: Int(bitPattern: index))
            try vector.insert(bit, at: index)
            let grown = bits(vector) == expected
            let read = try vector.get(index)
            let removed = try vector.remove(at: index)
            let restored = bits(vector) == before
            let beyond: Index<Bit> = vector.count.map(Ordinal.init)
            var refused = false
            do throws(Value.Failure) {
                _ = try vector.get(beyond)
            } catch {
                refused = true
            }
            return grown && read == (bit == .one) && removed == read && restored && refused
        }
    }
#endif
