public import Bit
public import Cardinal
import Carrier
public import Index
public import Ordinal
import Tagged

extension Bit {

    @safe
    public struct Vector: ~Copyable {
        @usableFromInline
        package var _words: UnsafeMutablePointer<UInt>

        @usableFromInline
        package let _wordCount: Tagged<UInt, Cardinal>

        public let capacity: Index<Bit>.Count

        @inlinable
        public init(capacity: Index<Bit>.Count) {
            let pack = Bit.Pack<UInt>(count: capacity, bitsPerWord: .bitsPerWord)

            self._wordCount = pack.words.count
            self.capacity = capacity

            if _wordCount > .zero {
                let wordCount = Int(bitPattern: _wordCount.underlying.rawValue)
                unsafe self._words = .allocate(capacity: wordCount)
                unsafe _words.initialize(repeating: 0, count: wordCount)
            } else {

                guard let sentinel = unsafe UnsafeMutablePointer<UInt>(bitPattern: 0x1) else {
                    preconditionFailure("The address 0x1 is non-null")
                }
                unsafe self._words = sentinel
            }
        }

        deinit {
            if _wordCount > .zero {
                unsafe _words.deallocate()
            }
        }
    }
}

extension Bit.Vector {

    @inlinable
    public subscript(index: Index<Bit>) -> Bool {
        get {
            precondition(index < capacity, "Index out of bounds")
            let location = Bit.Pack<UInt>.Location(index: index, bitsPerWord: .bitsPerWord)
            return unsafe (_words[location.word] & location.mask) != 0
        }
        nonmutating set {
            precondition(index < capacity, "Index out of bounds")
            let location = Bit.Pack<UInt>.Location(index: index, bitsPerWord: .bitsPerWord)
            let current = unsafe _words[location.word]
            if newValue {
                unsafe _words[location.word] = current | location.mask
            } else {
                unsafe _words[location.word] = current & ~location.mask
            }
        }
    }
}

extension Bit.Vector {

    @inlinable
    public var isEmpty: Bool { allFalse }

    @inlinable
    public var isFull: Bool { allTrue }
}

extension Bit.Vector {

    @inlinable
    public func withUnsafeWords<R>(_ body: (UnsafeBufferPointer<UInt>) -> R) -> R {
        return unsafe body(UnsafeBufferPointer(start: _words, count: _wordCount))
    }

    @inlinable
    public func withUnsafeMutableWords<R>(_ body: (UnsafeMutableBufferPointer<UInt>) -> R) -> R {
        return unsafe body(UnsafeMutableBufferPointer(start: _words, count: _wordCount))
    }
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
    public mutating func take() -> Bit.Vector {
        var empty = Bit.Vector(capacity: capacity)
        swap(&self, &empty)
        return empty
    }
}

extension Bit.Vector {

    @inlinable
    public nonmutating func toggle(_ index: Index<Bit>) {
        precondition(index < capacity, "Index out of bounds")
        let location = Bit.Pack<UInt>.Location(index: index, bitsPerWord: .bitsPerWord)
        let current = unsafe _words[location.word]
        unsafe _words[location.word] = current ^ location.mask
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
