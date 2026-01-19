import Foundation
import SwiftUI
import Combine

/// ViewModel for the Lock Screen
@MainActor
class LockScreenViewModel: ObservableObject {
    @Published var remainingTime: TimeInterval = 0
    @Published var isShowingScanner = false
    @Published var isShowingEmergencyConfirmation = false
    @Published var scanResult: ScanResult?
    @Published var isProcessing = false
    
    private let appState: AppState
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    var session: BrickSession? {
        appState.currentSession
    }
    
    var emergencyExitsRemaining: Int {
        appState.emergencyExitState.remainingExits
    }
    
    var hasEmergencyExits: Bool {
        appState.emergencyExitState.hasExitsRemaining
    }
    
    var formattedRemainingTime: String {
        let hours = Int(remainingTime) / 3600
        let minutes = (Int(remainingTime) % 3600) / 60
        let seconds = Int(remainingTime) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    var progress: Double {
        session?.progress ?? 0
    }
    
    init(appState: AppState = .shared) {
        self.appState = appState
        startTimer()
    }
    
    deinit {
        timer?.invalidate()
    }
    
    // MARK: - Timer
    
    private func startTimer() {
        updateRemainingTime()
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateRemainingTime()
            }
        }
    }
    
    private func updateRemainingTime() {
        guard let session = session else {
            remainingTime = 0
            return
        }
        
        remainingTime = session.remainingTime
        
        // Auto-unbrick if expired
        if session.hasExpired {
            Task {
                await appState.endBrickSession()
            }
        }
    }
    
    // MARK: - Actions
    
    func showScanner() {
        isShowingScanner = true
    }
    
    func hideScanner() {
        isShowingScanner = false
    }
    
    func handleScannedCode(_ code: String) async {
        isProcessing = true
        defer { isProcessing = false }
        
        let success = await appState.validateQRCode(code)
        
        if success {
            scanResult = .success
            isShowingScanner = false
        } else {
            scanResult = .invalid
        }
    }
    
    func showEmergencyConfirmation() {
        isShowingEmergencyConfirmation = true
    }
    
    func useEmergencyExit() async -> Bool {
        isProcessing = true
        defer { isProcessing = false }
        
        return await appState.useEmergencyExit()
    }
    
    func clearScanResult() {
        scanResult = nil
    }
}

// MARK: - Scan Result

enum ScanResult {
    case success
    case invalid
    
    var message: String {
        switch self {
        case .success:
            return "QR code verified! Unlocking..."
        case .invalid:
            return "Invalid QR code. Please try again."
        }
    }
    
    var isSuccess: Bool {
        self == .success
    }
}

