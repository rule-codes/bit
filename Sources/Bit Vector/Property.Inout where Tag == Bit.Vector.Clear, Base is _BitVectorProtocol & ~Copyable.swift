#if Vector
    public import Bit_Pattern
    public import Cardinal
    import Carrier
    public import Difference
    public import Index
    public import Ordinal
    public import Ownership
    public import Property
    public import Tagged

    extension Property.Inout where Tag == Bit.Vector.Clear, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public func range(_ range: Swift::Range<Index<Bit>>) {
            guard range.upperBound > range.lowerBound else { return }
            precondition(
                range.upperBound <= base.value.count.map(Ordinal.init)
            )

            let startLoc = Bit.Pack<UInt>.Location(index: range.lowerBound)

            let endIndex = {
                do {
                    return try range.upperBound.predecessor.exact()
                } catch {
                    preconditionFailure()
                }
            }()
            let endLoc = Bit.Pack<UInt>.Location(index: endIndex)
            let startBit = Index<Bit>.Count(
                _unchecked: startLoc.bit.underlying.magnitude.value
            )
            let endBit = Index<Bit>.Count(
                _unchecked: endLoc.bit.underlying.magnitude.value
            )

            let startWord = Int(bitPattern: startLoc.word)
            let endWord = Int(bitPattern: endLoc.word)

            let lowMask = (Bit.Pattern<UInt>.Mask.ones << startBit).underlying

            let maxBitIndex = {
                do {
                    return try Bit.Pack<UInt>.width.subtract.exact(.one)
                } catch {
                    preconditionFailure()
                }
            }()

            let highShift = {
                do {
                    return try maxBitIndex.subtract.exact(endBit)
                } catch {
                    preconditionFailure()
                }
            }()
            let highMask = (Bit.Pattern<UInt>.Mask.ones >> highShift).underlying

            if startWord == endWord {
                let current = base.value[word: Base._word(startWord)]
                base.value[word: Base._word(startWord)] = current & ~(lowMask & highMask)
            } else {
                let startCurrent = base.value[word: Base._word(startWord)]
                base.value[word: Base._word(startWord)] = startCurrent & ~lowMask
                var w = startWord + 1
                while w < endWord {
                    base.value[word: Base._word(w)] = 0
                    w += 1
                }
                let endCurrent = base.value[word: Base._word(endWord)]
                base.value[word: Base._word(endWord)] = endCurrent & ~highMask
            }
        }
    }

    extension Property.Inout where Tag == Bit.Vector.Clear, Base: _BitVectorProtocol & ~Copyable {

        @inlinable
        public func all() {
            Base._clear(&base.value)
        }
    }
#endif
