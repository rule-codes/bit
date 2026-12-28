# bit

Use this package when a value is a single binary digit and should be typed as one rather than as Swift.Bool: start from Bit, convert at the edges with Bit.init(_:) and Swift.Bool.init(_:), and enable the Finite trait to treat Bit as a two-element finite type or the Algebra trait to compute with it as a Boolean algebra or as the field...

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/bit", branch: "main")`
- `.product(name: "Bit", package: "bit")`
- `.product(name: "Bit Pattern", package: "bit")`
- `.product(name: "Bit Vector", package: "bit")`, which needs `traits: ["Vector"]` on the `.package` line

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Bit` (library)
- `Bit Pattern` (library)
- `Bit Vector` (library)

## Traits

- `Finite`
- `Algebra`
- `Vector`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Bit

- `Bit` (enum)
- `Bit.Order` (enum)

### Bit_Pattern

- `Bit.Pattern` (enum)
- `Bit.Pattern.Mask` (struct)
- `Bit.Pattern.Ones` (struct)
- `Bit.Pattern.Ones.Iterator` (struct)
- `Bit.Pattern.Zeros` (struct)

### Bit_Vector

- `Bit.Pack` (struct)
- `Bit.Pack.Bits` (struct)
- `Bit.Pack.Location` (struct)
- `Bit.Pack.Words` (struct)
- `Bit.Vector` (struct)
- `Bit.Vector.Bounded` (struct)
- `Bit.Vector.Bounded.All` (enum)
- `Bit.Vector.Bounded.Capacity` (enum)
- `Bit.Vector.Bounded.Error` (typealias)
- `Bit.Vector.Bounded.Iterator` (typealias)
- `Bit.Vector.Bounded.Statistic` (enum)
- `Bit.Vector.Clear` (enum)
- `Bit.Vector.Dynamic` (struct)
- `Bit.Vector.Dynamic.All` (enum)
- `Bit.Vector.Dynamic.Error` (typealias)
- `Bit.Vector.Dynamic.Iterator` (typealias)
- `Bit.Vector.Dynamic.Statistic` (enum)
- `Bit.Vector.Error` (enum)
- `Bit.Vector.Inline` (struct)
- `Bit.Vector.Inline.All` (enum)
- `Bit.Vector.Inline.All.View` (typealias)
- `Bit.Vector.Inline.Capacity` (enum)
- `Bit.Vector.Inline.Capacity.View` (typealias)
- `Bit.Vector.Inline.Error` (typealias)
- `Bit.Vector.Inline.Iterator` (typealias)
- `Bit.Vector.Inline.Statistic` (enum)
- `Bit.Vector.Inline.Statistic.View` (typealias)
- `Bit.Vector.Ones` (enum)
- `Bit.Vector.Ones.Bounded` (typealias)
- `Bit.Vector.Ones.Inline` (typealias)
- `Bit.Vector.Ones.Static` (typealias)
- `Bit.Vector.Ones.View` (struct)
- `Bit.Vector.Ones.View.Element` (typealias)
- `Bit.Vector.Ones.View.IterableIterator` (typealias)
- `Bit.Vector.Pop` (enum)
- `Bit.Vector.Protocol` (typealias)
- `Bit.Vector.Resizable` (typealias)
- `Bit.Vector.Retention` (enum)
- `Bit.Vector.Set` (enum)
- `Bit.Vector.Static` (struct)
- `Bit.Vector.Value` (typealias)
- `Bit.Vector.Zeros` (enum)
- `Bit.Vector.Zeros.Bounded` (typealias)
- `Bit.Vector.Zeros.Inline` (typealias)
- `Bit.Vector.Zeros.Static` (typealias)
- `Bit.Vector.Zeros.View` (struct)
- `Bit.Vector.Zeros.View.Element` (typealias)
- `Bit.Vector.Zeros.View.IterableIterator` (typealias)
