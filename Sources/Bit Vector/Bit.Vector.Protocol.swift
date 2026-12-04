#if Vector
    import Carrier
    public import Index
    public import Ordinal
    import Tagged

    extension Bit.Vector {

        public typealias `Protocol` = _BitVectorProtocol
    }

    public protocol _BitVectorProtocol: ~Copyable {

        var count: Index<Bit>.Count { get }

        subscript(word index: Index<UInt>) -> UInt { get set }

        subscript(index: Index<Bit>) -> Bool { get set }
    }
#endif
