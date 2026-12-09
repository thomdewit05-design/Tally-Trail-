/// Deterministic random generator (SplitMix64).
///
/// The daily puzzle relies on every device producing the same board from the
/// same seed, so nothing here may depend on the standard library's random
/// algorithms, which are free to change between Swift versions.
public struct SeededRandom: Sendable {
    private var state: UInt64

    public init(seed: UInt64) {
        state = seed
    }

    /// A generator whose sequence depends on both `seed` and `stream`, so the
    /// same seed gives unrelated boards for different difficulty levels.
    public init(seed: UInt64, stream: UInt64) {
        var mixer = SeededRandom(seed: seed)
        let mixed = mixer.next()
        state = mixed ^ (stream &* 0xD6E8_FEB8_6659_FD93)
    }

    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Uniform integer in `0..<bound`, without modulo bias.
    public mutating func int(below bound: Int) -> Int {
        precondition(bound > 0, "bound must be positive")
        let range = UInt64(bound)
        let remainder = (UInt64.max % range + 1) % range
        let limit = UInt64.max - remainder
        var value = next()
        while value > limit {
            value = next()
        }
        return Int(value % range)
    }

    /// Uniform integer in a closed range.
    public mutating func int(in range: ClosedRange<Int>) -> Int {
        range.lowerBound + int(below: range.count)
    }
}
