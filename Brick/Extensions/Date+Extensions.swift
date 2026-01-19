import Foundation

extension Date {
    /// Format as relative time string (e.g., "2 hours ago")
    var relativeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Format as short date and time
    var shortDateTimeString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    /// Format as medium date
    var mediumDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }
    
    /// Time interval until this date
    var timeUntil: TimeInterval {
        timeIntervalSince(Date())
    }
    
    /// Time interval since this date
    var timeSince: TimeInterval {
        Date().timeIntervalSince(self)
    }
    
    /// Check if date is in the past
    var isInPast: Bool {
        self < Date()
    }
    
    /// Check if date is in the future
    var isInFuture: Bool {
        self > Date()
    }
}

extension TimeInterval {
    /// Format as hours:minutes:seconds
    var formattedHMS: String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        let seconds = Int(self) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    /// Format as human-readable duration
    var humanReadable: String {
        let hours = Int(self) / 3600
        let minutes = (Int(self) % 3600) / 60
        
        if hours > 0 && minutes > 0 {
            return "\(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours) hour\(hours > 1 ? "s" : "")"
        } else if minutes > 0 {
            return "\(minutes) minute\(minutes > 1 ? "s" : "")"
        } else {
            return "Less than a minute"
        }
    }
    
    // Convenience initializers
    static func hours(_ hours: Int) -> TimeInterval {
        TimeInterval(hours * 3600)
    }
    
    static func minutes(_ minutes: Int) -> TimeInterval {
        TimeInterval(minutes * 60)
    }
}

