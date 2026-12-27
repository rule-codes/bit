#if Vector
    public import Cardinal
    public import Index

    extension Bit.Vector {

        public typealias Value = _BitVectorValue
    }

    public protocol _BitVectorValue: _BitVectorProtocol, Sendable {

        associatedtype Failure: Swift::Error

        static func _require(_ left: Index<Bit>.Count, matches right: Index<Bit>.Count) throws(Failure)
    }

    extension _BitVectorValue {

        @inlinable
        func _matches(_ other: Self) -> Bool {
            count == other.count && _offsets().allSatisfy { offset in _load(offset) == other._load(offset) }
        }

        @inlinable
        func _feed(_ hasher: inout Hasher) {
            hasher.combine(count)
            for offset in _offsets() {
                hasher.combine(_load(offset))
            }
        }
    }

    extension _BitVectorValue {

        @inlinable
        public static func &= (lhs: inout Self, rhs: Self) throws(Failure) {
            try _require(lhs.count, matches: rhs.count)
            lhs._merge(rhs) { $0 & $1 }
        }

        @inlinable
        public static func |= (lhs: inout Self, rhs: Self) throws(Failure) {
            try _require(lhs.count, matches: rhs.count)
            lhs._merge(rhs) { $0 | $1 }
        }

        @inlinable
        public static func ^= (lhs: inout Self, rhs: Self) throws(Failure) {
            try _require(lhs.count, matches: rhs.count)
            lhs._merge(rhs) { $0 ^ $1 }
        }

        @inlinable
        public static func & (lhs: Self, rhs: Self) throws(Failure) -> Self {
            var result = lhs
            try result &= rhs
            return result
        }

        @inlinable
        public static func | (lhs: Self, rhs: Self) throws(Failure) -> Self {
            var result = lhs
            try result |= rhs
            return result
        }

        @inlinable
        public static func ^ (lhs: Self, rhs: Self) throws(Failure) -> Self {
            var result = lhs
            try result ^= rhs
            return result
        }

        @inlinable
        public mutating func toggle() {
            _complement()
        }

        @inlinable
        public static prefix func ~ (vector: Self) -> Self {
            var result = vector
            result._complement()
            return result
        }

        @inlinable
        public static func <<= (lhs: inout Self, rhs: Index<Bit>.Count) {
            lhs._shiftUp(by: rhs)
        }

        @inlinable
        public static func >>= (lhs: inout Self, rhs: Index<Bit>.Count) {
            lhs._shiftDown(by: rhs)
        }

        @inlinable
        public static func << (lhs: Self, rhs: Index<Bit>.Count) -> Self {
            var result = lhs
            result <<= rhs
            return result
        }

        @inlinable
        public static func >> (lhs: Self, rhs: Index<Bit>.Count) -> Self {
            var result = lhs
            result >>= rhs
            return result
        }
    }
#endif
