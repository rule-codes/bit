#if Vector
    public import Bit
    public import Ratio
    import Cardinal
    import Difference
    import Index
    import Ordinal
    import Tagged
    import Magnitude
    import Rational

    extension Ratio where From == UInt, To == Bit {

        @available(*, deprecated, renamed: "width")
        @inlinable
        public static var bitsPerWord: Self { width }
    }
#endif
