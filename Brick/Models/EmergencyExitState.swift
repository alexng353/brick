import Foundation

/// Tracks the user's emergency exit allowance
struct EmergencyExitState: Codable, Equatable {
    /// Maximum number of emergency exits allowed
    static let maxExits: Int = 5
    
    /// Number of remaining emergency exits
    var remainingExits: Int
    
    /// History of when emergency exits were used
    var usageHistory: [Date]
    
    /// Whether any emergency exits remain
    var hasExitsRemaining: Bool {
        remainingExits > 0
    }
    
    /// Default state with full exits available
    static var initial: EmergencyExitState {
        EmergencyExitState(remainingExits: maxExits, usageHistory: [])
    }
    
    init(remainingExits: Int = EmergencyExitState.maxExits, usageHistory: [Date] = []) {
        self.remainingExits = remainingExits
        self.usageHistory = usageHistory
    }
    
    /// Use one emergency exit
    /// - Returns: true if successful, false if no exits remain
    mutating func useExit() -> Bool {
        guard hasExitsRemaining else { return false }
        remainingExits -= 1
        usageHistory.append(Date())
        return true
    }
    
    /// Formatted string showing exits status
    var statusText: String {
        "\(remainingExits) of \(Self.maxExits) remaining"
    }
}

