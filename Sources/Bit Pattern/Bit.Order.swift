public import Bit

extension Bit {

    @frozen public enum Order: Hashable, Swift::Sendable {

        case msb

        case lsb
    }
}

extension Bit.Order {

    @inlinable
    public static func opposite(_ order: Bit.Order) -> Bit.Order {
        switch order {
        case .msb: return .lsb
        case .lsb: return .msb
        }
    }

    @inlinable
    public var opposite: Bit.Order {
        Self.opposite(self)
    }
}

extension Bit.Order: Swift::CaseIterable {

    public static var allCases: [Bit.Order] { [.msb, .lsb] }
}
