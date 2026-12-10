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

    extension Ratio where To == Bit, From: FixedWidthInteger {

        @inlinable
        public static var width: Self { .init(From.bitWidth) }
    }
#endif
