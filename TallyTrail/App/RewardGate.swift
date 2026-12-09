import Foundation

/// The things a player can earn by choosing to watch a rewarded video.
enum RewardKind {
    case hint
    case undos
    case streakRescue
    case archiveDay
}

/// Asks for a reward and reports whether it was earned. The game only talks
/// to this protocol, so it does not know where the reward comes from.
@MainActor
protocol RewardGate {
    func request(_ kind: RewardKind, completion: @escaping (Bool) -> Void)
}

/// Stand-in until the advertising phase: grants every reward at once.
/// Phase 4 replaces it with a gate that plays a rewarded video first.
struct InstantRewardGate: RewardGate {
    func request(_ kind: RewardKind, completion: @escaping (Bool) -> Void) {
        completion(true)
    }
}
