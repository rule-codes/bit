#if Vector
    public import Bit
    import Cardinal
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit {

        // UNFROZEN: storage is an implementation detail and may change
        @safe
        public struct Vector: ~Copyable {
            @usableFromInline
            package let _words: UnsafeMutableBufferPointer<UInt>

            public let capacity: Index<Bit>.Count

            @inlinable
            public init(capacity: Index<Bit>.Count) {
                self.capacity = capacity
                let extent = Bit.Pack<UInt>._extent(capacity)
                if extent > 0 {
                    unsafe self._words = .allocate(capacity: extent)
                    unsafe _words.initialize(repeating: 0)
                } else {
                    unsafe self._words = UnsafeMutableBufferPointer(start: nil, count: 0)
                }
            }

            deinit {
                unsafe _words.deallocate()
            }
        }
    }

    extension Bit.Vector {

        @inlinable
        public subscript(index: Index<Bit>) -> Bool {
            get {
                precondition(index < capacity)
                let location = Bit.Pack<UInt>.Location(index: index)
                return unsafe _words[Int(bitPattern: location.word)] & location.mask != 0
            }
            nonmutating set {
                precondition(index < capacity)
                let location = Bit.Pack<UInt>.Location(index: index)
                let offset = Int(bitPattern: location.word)
                let rest = unsafe _words[offset] & ~location.mask
                unsafe _words[offset] = rest | (newValue ? location.mask : 0)
            }
        }
    }

    extension Bit.Vector {

        @inlinable
        public var count: Index<Bit>.Count { capacity }

        @inlinable
        public var isEmpty: Bool { _isClear }

        @inlinable
        public var isFull: Bool { _isSet }
    }

    extension Bit.Vector {

        @inlinable
        public var ones: Ones.View {
            @_lifetime(borrow self)
            borrowing get {
                Ones.View(vector: self)
            }
        }
    }

    extension Bit.Vector {

        @inlinable
        public var zeros: Zeros.View {
            @_lifetime(borrow self)
            borrowing get {
                Zeros.View(vector: self)
            }
        }
    }
#endif
