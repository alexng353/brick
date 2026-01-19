import Foundation
import FamilyControls

/// Represents an active or past brick session
struct BrickSession: Codable, Equatable {
    let id: UUID
    let startTime: Date
    let duration: TimeInterval
    var isActive: Bool
    
    /// Maximum allowed duration: 24 hours
    static let maxDuration: TimeInterval = 86400
    
    /// Computed end time based on start time and duration
    var endTime: Date {
        startTime.addingTimeInterval(duration)
    }
    
    /// Whether the session has expired (past end time)
    var hasExpired: Bool {
        Date() >= endTime
    }
    
    /// Remaining time in the session
    var remainingTime: TimeInterval {
        max(0, endTime.timeIntervalSince(Date()))
    }
    
    /// Progress from 0.0 to 1.0
    var progress: Double {
        let elapsed = Date().timeIntervalSince(startTime)
        return min(1.0, elapsed / duration)
    }
    
    init(id: UUID = UUID(), startTime: Date = Date(), duration: TimeInterval, isActive: Bool = true) {
        // Enforce maximum duration of 24 hours
        self.id = id
        self.startTime = startTime
        self.duration = min(duration, Self.maxDuration)
        self.isActive = isActive
    }
}

// MARK: - Duration Presets
extension BrickSession {
    enum DurationPreset: CaseIterable, Identifiable {
        case fifteenMinutes
        case thirtyMinutes
        case oneHour
        case twoHours
        case fourHours
        case eightHours
        case twelveHours
        case twentyFourHours
        case custom
        
        var id: String { title }
        
        var duration: TimeInterval {
            switch self {
            case .fifteenMinutes: return 15 * 60
            case .thirtyMinutes: return 30 * 60
            case .oneHour: return 60 * 60
            case .twoHours: return 2 * 60 * 60
            case .fourHours: return 4 * 60 * 60
            case .eightHours: return 8 * 60 * 60
            case .twelveHours: return 12 * 60 * 60
            case .twentyFourHours: return 24 * 60 * 60
            case .custom: return 60 * 60 // Default 1 hour for custom
            }
        }
        
        var title: String {
            switch self {
            case .fifteenMinutes: return "15 min"
            case .thirtyMinutes: return "30 min"
            case .oneHour: return "1 hour"
            case .twoHours: return "2 hours"
            case .fourHours: return "4 hours"
            case .eightHours: return "8 hours"
            case .twelveHours: return "12 hours"
            case .twentyFourHours: return "24 hours"
            case .custom: return "Custom"
            }
        }
    }
}

