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

        /// The bits of one `From` word: its whole width, `From.bitWidth`.
        @inlinable
        public static var width: Self { .init(From.bitWidth) }

        @available(*, deprecated, renamed: "width")
        @inlinable
        public static var bitWidth: Self { width }
    }
#endif
