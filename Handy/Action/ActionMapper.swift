import Foundation

/// Maps gesture types to media actions. Provides a single point of configuration
/// for what each gesture does.
final class ActionMapper {
    private let mediaController: MediaController

    init(mediaController: MediaController) {
        self.mediaController = mediaController
    }

    func execute(_ gesture: GestureType) {
        switch gesture {
        case .openPalm:
            mediaController.pause()
        case .fist:
            mediaController.play()
        case .thumbsUp:
            mediaController.volumeUp()
        case .thumbsDown:
            mediaController.volumeDown()
        case .swipeRight:
            mediaController.nextTrack()
        case .swipeLeft:
            mediaController.previousTrack()
        case .unknown:
            break
        }
    }

    /// All active gesture-to-action mappings for display in the gesture guide.
    static var allMappings: [(gesture: GestureType, action: String)] {
        GestureType.allCases
            .filter { $0 != .unknown }
            .map { ($0, $0.actionDescription) }
    }
}
