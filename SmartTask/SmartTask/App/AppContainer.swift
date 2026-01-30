import Foundation
import Observation

@Observable
final class AppContainer {
    static let shared = AppContainer()
    
    @MainActor let locationManager = LocationManager()
    let nlpParser = NLPParser()
    
    private init() {}
}