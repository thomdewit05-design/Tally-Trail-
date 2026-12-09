import Foundation

/// The things a player can earn by choosing to watch a rewarded video.
enum RewardKind: String {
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

/// Plays a rewarded video and grants the reward only when it was watched to
/// the end. When no video is available the player gets a short message and
/// no reward; the game carries on either way.
@MainActor
final class AdRewardGate: RewardGate {
    private let ads: AdService
    private let onTap: (RewardKind) -> Void
    private let onUnavailable: () -> Void

    init(ads: AdService, onTap: @escaping (RewardKind) -> Void, onUnavailable: @escaping () -> Void) {
        self.ads = ads
        self.onTap = onTap
        self.onUnavailable = onUnavailable
    }

    func request(_ kind: RewardKind, completion: @escaping (Bool) -> Void) {
        onTap(kind)
        ads.showRewarded { [onUnavailable] outcome in
            switch outcome {
            case .rewarded:
                completion(true)
            case .dismissed:
                completion(false)
            case .unavailable:
                onUnavailable()
                completion(false)
            }
        }
    }
}
