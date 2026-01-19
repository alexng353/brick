import Foundation
import SwiftUI
import FamilyControls
import ManagedSettings

/// Central app state manager
@MainActor
class AppState: ObservableObject {
    static let shared = AppState()
    
    // MARK: - Published Properties
    @Published var currentSession: BrickSession?
    @Published var emergencyExitState: EmergencyExitState = .initial
    @Published var qrSecret: QRSecret?
    @Published var profiles: [BlockingProfile] = []
    @Published var selectedProfile: BlockingProfile?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Services
    private let keychainService = KeychainService.shared
    private let managedSettingsStore = ManagedSettingsStore()
    
    // MARK: - Keys
    private enum StorageKeys {
        static let brickSession = "brick_session"
        static let emergencyExit = "emergency_exit"
        static let qrSecret = "qr_secret"
        static let profiles = "blocking_profiles"
        static let selectedProfileId = "selected_profile_id"
    }
    
    private init() {}
    
    // MARK: - QR Secret Management
    
    func setupQRSecret() {
        if let existingSecret: QRSecret = keychainService.load(key: StorageKeys.qrSecret) {
            qrSecret = existingSecret
        } else {
            let newSecret = QRSecret.generate()
            keychainService.save(newSecret, key: StorageKeys.qrSecret)
            qrSecret = newSecret
        }
    }
    
    func regenerateQRSecret() {
        let newSecret = QRSecret.generate()
        keychainService.save(newSecret, key: StorageKeys.qrSecret)
        qrSecret = newSecret
    }
    
    // MARK: - Profile Management
    
    func loadProfiles() {
        if let savedProfiles: [BlockingProfile] = keychainService.load(key: StorageKeys.profiles) {
            profiles = savedProfiles
        }
        
        // Load selected profile
        if let selectedId: String = keychainService.loadString(key: StorageKeys.selectedProfileId),
           let uuid = UUID(uuidString: selectedId),
           let profile = profiles.first(where: { $0.id == uuid }) {
            selectedProfile = profile
        }
    }
    
    func saveProfiles() {
        keychainService.save(profiles, key: StorageKeys.profiles)
    }
    
    func addProfile(_ profile: BlockingProfile) {
        profiles.append(profile)
        saveProfiles()
    }
    
    func updateProfile(_ profile: BlockingProfile) {
        if let index = profiles.firstIndex(where: { $0.id == profile.id }) {
            profiles[index] = profile
            saveProfiles()
            
            // Update selected profile if it was updated
            if selectedProfile?.id == profile.id {
                selectedProfile = profile
            }
        }
    }
    
    func deleteProfile(_ profile: BlockingProfile) {
        profiles.removeAll { $0.id == profile.id }
        saveProfiles()
        
        // Clear selected if deleted
        if selectedProfile?.id == profile.id {
            selectedProfile = nil
            keychainService.delete(key: StorageKeys.selectedProfileId)
        }
    }
    
    func selectProfile(_ profile: BlockingProfile?) {
        selectedProfile = profile
        if let profile = profile {
            keychainService.saveString(profile.id.uuidString, key: StorageKeys.selectedProfileId)
        } else {
            keychainService.delete(key: StorageKeys.selectedProfileId)
        }
    }
    
    // MARK: - Brick Session Management
    
    func startBrickSession(duration: TimeInterval) async {
        guard let profile = selectedProfile, profile.hasApps else {
            errorMessage = "Please select a profile with apps first."
            return
        }
        
        isLoading = true
        defer { isLoading = false }
        
        // Create new session
        let session = BrickSession(duration: duration)
        currentSession = session
        
        // Save session
        saveBrickSession()
        
        // Apply app shields from selected profile
        applyAppShields(from: profile)
    }
    
    func endBrickSession() async {
        isLoading = true
        defer { isLoading = false }
        
        // Remove shields
        removeAppShields()
        
        // Clear session
        currentSession = nil
        keychainService.delete(key: StorageKeys.brickSession)
    }
    
    func loadBrickSession() {
        if let session: BrickSession = keychainService.load(key: StorageKeys.brickSession) {
            currentSession = session
        }
    }
    
    private func saveBrickSession() {
        guard let session = currentSession else { return }
        keychainService.save(session, key: StorageKeys.brickSession)
    }
    
    // MARK: - Emergency Exit
    
    func useEmergencyExit() async -> Bool {
        guard emergencyExitState.useExit() else { return false }
        saveEmergencyExitState()
        await endBrickSession()
        return true
    }
    
    func loadEmergencyExitState() {
        if let state: EmergencyExitState = keychainService.load(key: StorageKeys.emergencyExit) {
            emergencyExitState = state
        } else {
            emergencyExitState = .initial
            saveEmergencyExitState()
        }
    }
    
    private func saveEmergencyExitState() {
        keychainService.save(emergencyExitState, key: StorageKeys.emergencyExit)
    }
    
    // MARK: - QR Code Validation
    
    func validateQRCode(_ scannedData: String) async -> Bool {
        guard let secret = qrSecret else { return false }
        
        if secret.validate(scannedData: scannedData) {
            await endBrickSession()
            return true
        }
        return false
    }
    
    // MARK: - App Shielding
    
    private func applyAppShields(from profile: BlockingProfile) {
        let selection = profile.activitySelection
        managedSettingsStore.shield.applications = selection.applicationTokens
        managedSettingsStore.shield.applicationCategories = .specific(selection.categoryTokens)
        managedSettingsStore.shield.webDomainCategories = .specific(selection.categoryTokens)
    }
    
    private func removeAppShields() {
        managedSettingsStore.shield.applications = nil
        managedSettingsStore.shield.applicationCategories = nil
        managedSettingsStore.shield.webDomainCategories = nil
    }
}

