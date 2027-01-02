#if Vector
    import Bit_Vector
    import Bit_Vector_Test_Support
    import Testing

    extension Bit.Vector.Laws {
        @Suite struct Unit {

            @Test(arguments: [0, 1, 63, 64, 129] as [UInt])
            func `A bit is read where it was written, in its own word`(position: UInt) {
                let index = Index<Bit>(position)
                var fixed = Bit.Vector(capacity: 130)
                var dynamic = Bit.Vector.Dynamic(repeating: .zero, count: 130)
                let fixedKeeps = Bit.Vector.Laws.addressing(&fixed, at: index)
                let dynamicKeeps = Bit.Vector.Laws.addressing(&dynamic, at: index)
                #expect(fixedKeeps)
                #expect(dynamicKeeps)
            }

            @Test
            func `Combining two vectors combines them bit by bit`() {
                let left = Bit.Vector.Dynamic([true, true, false, false])
                let right = Bit.Vector.Dynamic([true, false, true, false])
                #expect(throws: Never.self) {
                    let keeps = try Bit.Vector.Laws.combining(left, right)
                    #expect(keeps)
                }
            }

            @Test(arguments: [0, 2, 70] as [UInt])
            func `Removing an inserted bit gives the vector back`(position: UInt) throws {
                let index = Index<Bit>(position)
                var vector = Bit.Vector.Dynamic((0..<70).map { $0.isMultiple(of: 3) })
                let one = try Bit.Vector.Laws.resizing(&vector, inserting: .one, at: index)
                let zero = try Bit.Vector.Laws.resizing(&vector, inserting: .zero, at: index)
                #expect(one)
                #expect(zero)
            }
        }
    }
#endif
