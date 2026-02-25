import Foundation
import Observation

@Observable
final class AppState {
    static let shared = AppState()

    private let defaults = UserDefaults(suiteName: "group.com.belhomme.SmartTask")

    var currentContext: String {
        didSet {
            defaults?.set(currentContext, forKey: "currentContext")
        }
    }

    private init() {
        self.currentContext =
            UserDefaults(suiteName: "group.com.belhomme.SmartTask")?.string(
                forKey: "currentContext") ?? "All"
    }
}
