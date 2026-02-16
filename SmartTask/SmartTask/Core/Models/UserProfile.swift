import Foundation
import SwiftData

@Model
/// Entity storing user-specific preferences and profile data.
/// Managed via SwiftData but separate from Task logic.
final class UserProfile {
    var name: String

    init(name: String = "") {
        self.name = name
    }
}
