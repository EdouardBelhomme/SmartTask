import Foundation
import WidgetKit

protocol WidgetReloading {
    func reloadAllTimelines()
}

struct RealWidgetReloader: WidgetReloading {
    func reloadAllTimelines() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}

struct MockWidgetReloader: WidgetReloading {
    func reloadAllTimelines() {
    }
}
