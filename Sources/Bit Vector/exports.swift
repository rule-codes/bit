#if Vector
    @_exported public import Addition
    @_exported public import Bit
    @_exported public import Cardinal
    @_exported public import Carrier
    @_exported public import Difference
    @_exported public import Index
    @_exported public import Iterator
    @_exported public import Magnitude
    @_exported public import Ordinal
    @_exported public import Ownership
    @_exported public import Property
    @_exported public import Ratio
    @_exported public import Rational
    @_exported public import Sequence
    @_exported public import Subtraction
    @_exported public import Tagged

    @available(*, deprecated, message: "rewrite: Iterator.`Protocol`")
    public typealias BitVectorElementIteratorProtocol = Iterator.`Protocol`

    @available(*, deprecated, message: "rewrite: Iterator.Materializing<$0>")
    public typealias BitVectorMaterializingIterator<
        Source: Iterator.`Protocol` & ~Copyable & ~Escapable
    > = Iterator.Materializing<Source>
    where Source.Element: Copyable & Escapable
#endif
