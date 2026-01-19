import Foundation
import FamilyControls
import ManagedSettings
import DeviceActivity

/// Service for managing Screen Time API interactions
@MainActor
class ScreenTimeService: ObservableObject {
    static let shared = ScreenTimeService()
    
    @Published var authorizationStatus: AuthorizationStatus = .notDetermined
    @Published var isRequestingAuthorization: Bool = false
    
    private let authCenter = AuthorizationCenter.shared
    private let managedSettingsStore = ManagedSettingsStore()
    private let deviceActivityCenter = DeviceActivityCenter()
    
    var isAuthorized: Bool {
        authorizationStatus == .approved
    }
    
    private init() {
        // Initialize with current status
        authorizationStatus = authCenter.authorizationStatus
    }
    
    /// Refresh the authorization status
    func refreshAuthorizationStatus() {
        authorizationStatus = authCenter.authorizationStatus
    }
    
    // MARK: - Authorization
    
    /// Request Screen Time authorization for individual use
    func requestAuthorization() async throws {
        isRequestingAuthorization = true
        defer { isRequestingAuthorization = false }
        
        do {
            try await authCenter.requestAuthorization(for: .individual)
            authorizationStatus = authCenter.authorizationStatus
        } catch {
            print("ScreenTimeService: Authorization failed: \(error)")
            throw ScreenTimeError.authorizationDenied
        }
    }
    
    // MARK: - App Shielding
    
    /// Apply shields to selected apps
    func shieldApps(_ selection: FamilyActivitySelection) {
        managedSettingsStore.shield.applications = selection.applicationTokens
        managedSettingsStore.shield.applicationCategories = .specific(selection.categoryTokens)
        managedSettingsStore.shield.webDomainCategories = .specific(selection.categoryTokens)
    }
    
    /// Remove all app shields
    func removeAllShields() {
        managedSettingsStore.shield.applications = nil
        managedSettingsStore.shield.applicationCategories = nil
        managedSettingsStore.shield.webDomainCategories = nil
    }
    
    /// Check if any shields are currently active
    var hasActiveShields: Bool {
        managedSettingsStore.shield.applications != nil ||
        managedSettingsStore.shield.applicationCategories != nil
    }
    
    // MARK: - Device Activity Scheduling
    
    /// Schedule an activity monitor for auto-unbrick
    func scheduleAutoUnbrick(at endTime: Date) throws {
        let calendar = Calendar.current
        let endComponents = calendar.dateComponents([.hour, .minute, .second], from: endTime)
        
        // Create a schedule that ends at the specified time
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: endComponents,
            repeats: false
        )
        
        do {
            try deviceActivityCenter.startMonitoring(
                .init("brick_session"),
                during: schedule
            )
        } catch {
            print("ScreenTimeService: Failed to schedule auto-unbrick: \(error)")
            throw ScreenTimeError.schedulingFailed
        }
    }
    
    /// Stop monitoring device activity
    func stopMonitoring() {
        deviceActivityCenter.stopMonitoring([.init("brick_session")])
    }
}

// MARK: - Errors

enum ScreenTimeError: LocalizedError {
    case authorizationDenied
    case schedulingFailed
    case shieldingFailed
    
    var errorDescription: String? {
        switch self {
        case .authorizationDenied:
            return "Screen Time authorization was denied. Please enable it in Settings."
        case .schedulingFailed:
            return "Failed to schedule the auto-unbrick timer."
        case .shieldingFailed:
            return "Failed to apply app restrictions."
        }
    }
}

// MARK: - Device Activity Name Extension

extension DeviceActivityName {
    init(_ name: String) {
        self.init(rawValue: name)
    }
}

