import Foundation
import SwiftUI
import FamilyControls

/// ViewModel for the Home screen
@MainActor
class HomeViewModel: ObservableObject {
    @Published var selectedDuration: BrickSession.DurationPreset = .oneHour
    @Published var customDuration: TimeInterval = 3600
    @Published var isShowingProfiles = false
    @Published var isShowingQRSetup = false
    @Published var isShowingBrickConfirmation = false
    @Published var errorMessage: String?
    @Published var showError = false
    
    private let appState: AppState
    private let screenTimeService: ScreenTimeService
    
    var selectedProfile: BlockingProfile? {
        appState.selectedProfile
    }
    
    var profiles: [BlockingProfile] {
        appState.profiles
    }
    
    var emergencyExitsRemaining: Int {
        appState.emergencyExitState.remainingExits
    }
    
    var hasProfileSelected: Bool {
        selectedProfile != nil && (selectedProfile?.hasApps ?? false)
    }
    
    var effectiveDuration: TimeInterval {
        selectedDuration == .custom ? customDuration : selectedDuration.duration
    }
    
    var formattedDuration: String {
        let hours = Int(effectiveDuration) / 3600
        let minutes = (Int(effectiveDuration) % 3600) / 60
        
        if hours > 0 && minutes > 0 {
            return "\(hours)h \(minutes)m"
        } else if hours > 0 {
            return "\(hours) hour\(hours > 1 ? "s" : "")"
        } else {
            return "\(minutes) minutes"
        }
    }
    
    init(appState: AppState = .shared, screenTimeService: ScreenTimeService = .shared) {
        self.appState = appState
        self.screenTimeService = screenTimeService
    }
    
    // MARK: - Actions
    
    func brickPhone() async {
        guard hasProfileSelected else {
            showError(message: "Please select a profile first.")
            return
        }
        
        await appState.startBrickSession(duration: effectiveDuration)
    }
    
    func showProfiles() {
        isShowingProfiles = true
    }
    
    func showQRSetup() {
        isShowingQRSetup = true
    }
    
    func confirmBrick() {
        isShowingBrickConfirmation = true
    }
    
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
}
