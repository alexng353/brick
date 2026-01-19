import SwiftUI
import FamilyControls

@main
struct BrickApp: App {
    @StateObject private var screenTimeService = ScreenTimeService.shared
    @StateObject private var appState = AppState.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(screenTimeService)
                .environmentObject(appState)
                .task {
                    await setupApp()
                }
        }
    }
    
    private func setupApp() async {
        // Refresh authorization status on launch
        screenTimeService.refreshAuthorizationStatus()
        
        // Check if we have an active brick session
        appState.loadBrickSession()
        appState.loadEmergencyExitState()
        appState.loadProfiles()
        
        // Setup QR secret if authorized
        if screenTimeService.isAuthorized {
            appState.setupQRSecret()
        }
        
        // Check for expired sessions
        if let session = appState.currentSession, session.hasExpired {
            await appState.endBrickSession()
        }
    }
}

// MARK: - Content View Router
struct ContentView: View {
    @EnvironmentObject var screenTimeService: ScreenTimeService
    @EnvironmentObject var appState: AppState
    @State private var hasCheckedAuth = false
    
    var body: some View {
        Group {
            if !hasCheckedAuth {
                // Loading state
                ZStack {
                    Color(red: 0.05, green: 0.05, blue: 0.12)
                        .ignoresSafeArea()
                    ProgressView()
                        .tint(.white)
                }
            } else if !screenTimeService.isAuthorized {
                OnboardingView()
            } else if appState.currentSession != nil && !(appState.currentSession?.hasExpired ?? true) {
                LockScreenView()
            } else {
                HomeView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: screenTimeService.isAuthorized)
        .animation(.easeInOut(duration: 0.3), value: appState.currentSession != nil)
        .task {
            // Small delay to ensure ScreenTimeService has initialized
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            screenTimeService.refreshAuthorizationStatus()
            hasCheckedAuth = true
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ScreenTimeService.shared)
        .environmentObject(AppState.shared)
}

