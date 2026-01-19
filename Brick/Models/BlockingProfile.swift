import Foundation
import FamilyControls
import ManagedSettings

/// A saved profile containing apps to block
struct BlockingProfile: Codable, Identifiable, Equatable {
    let id: UUID
    var name: String
    var iconName: String
    var colorHex: String
    var createdAt: Date
    var updatedAt: Date
    
    // Store the token data for persistence
    var applicationTokensData: Data?
    var categoryTokensData: Data?
    
    init(
        id: UUID = UUID(),
        name: String,
        iconName: String = "app.badge.fill",
        colorHex: String = "#FF6B6B",
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.iconName = iconName
        self.colorHex = colorHex
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    /// Get the FamilyActivitySelection from stored token data
    var activitySelection: FamilyActivitySelection {
        get {
            var selection = FamilyActivitySelection()
            
            if let appData = applicationTokensData,
               let tokens = try? JSONDecoder().decode(Set<ApplicationToken>.self, from: appData) {
                selection.applicationTokens = tokens
            }
            
            if let catData = categoryTokensData,
               let tokens = try? JSONDecoder().decode(Set<ActivityCategoryToken>.self, from: catData) {
                selection.categoryTokens = tokens
            }
            
            return selection
        }
        set {
            applicationTokensData = try? JSONEncoder().encode(newValue.applicationTokens)
            categoryTokensData = try? JSONEncoder().encode(newValue.categoryTokens)
            updatedAt = Date()
        }
    }
    
    /// Number of apps/categories in this profile
    var itemCount: Int {
        let selection = activitySelection
        return selection.applicationTokens.count + selection.categoryTokens.count
    }
    
    /// Check if profile has any apps selected
    var hasApps: Bool {
        itemCount > 0
    }
}

// MARK: - Preset Icons

extension BlockingProfile {
    static let availableIcons = [
        "app.badge.fill",
        "moon.fill",
        "sun.max.fill",
        "briefcase.fill",
        "book.fill",
        "gamecontroller.fill",
        "tv.fill",
        "message.fill",
        "camera.fill",
        "cart.fill",
        "heart.fill",
        "star.fill",
        "bolt.fill",
        "leaf.fill",
        "flame.fill",
        "drop.fill"
    ]
    
    static let availableColors = [
        "#FF6B6B", // Red
        "#FF8E53", // Orange
        "#FFD93D", // Yellow
        "#6BCB77", // Green
        "#4D96FF", // Blue
        "#9B59B6", // Purple
        "#E056FD", // Pink
        "#00D2D3", // Cyan
        "#576574", // Gray
    ]
}

// MARK: - Sample Profiles

extension BlockingProfile {
    static let sampleProfiles: [BlockingProfile] = [
        BlockingProfile(name: "Focus Mode", iconName: "moon.fill", colorHex: "#4D96FF"),
        BlockingProfile(name: "Sleep", iconName: "bed.double.fill", colorHex: "#9B59B6"),
        BlockingProfile(name: "Work", iconName: "briefcase.fill", colorHex: "#6BCB77"),
    ]
}

