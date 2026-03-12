import Foundation
import SwiftUI

@Observable
@MainActor
final class APILoadingState {
    static let shared = APILoadingState()
    var isWaitingForRateLimit = false
    var waitTimeRemaining: Int = 0
    private init() {}
}
