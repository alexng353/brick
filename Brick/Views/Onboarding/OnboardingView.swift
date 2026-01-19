import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var screenTimeService: ScreenTimeService
    @EnvironmentObject var appState: AppState
    
    @State private var currentStep = 0
    @State private var isRequestingPermission = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.12),
                    Color(red: 0.1, green: 0.08, blue: 0.18)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                TabView(selection: $currentStep) {
                    welcomeStep.tag(0)
                    howItWorksStep.tag(1)
                    permissionStep.tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page indicators
                HStack(spacing: 8) {
                    ForEach(0..<3) { index in
                        Circle()
                            .fill(currentStep == index ? Color.white : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 20)
                
                // Navigation buttons
                HStack(spacing: 16) {
                    if currentStep > 0 {
                        Button {
                            withAnimation {
                                currentStep -= 1
                            }
                        } label: {
                            Text("Back")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.white.opacity(0.6))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                    
                    Button {
                        handleNextAction()
                    } label: {
                        HStack(spacing: 8) {
                            if isRequestingPermission {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(0.8)
                            }
                            Text(nextButtonTitle)
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.8)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(isRequestingPermission)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .alert("Permission Required", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var nextButtonTitle: String {
        switch currentStep {
        case 0, 1: return "Continue"
        case 2: return "Enable Screen Time"
        default: return "Continue"
        }
    }
    
    private func handleNextAction() {
        switch currentStep {
        case 0, 1:
            withAnimation {
                currentStep += 1
            }
        case 2:
            requestPermission()
        default:
            break
        }
    }
    
    private func requestPermission() {
        isRequestingPermission = true
        
        Task {
            do {
                try await screenTimeService.requestAuthorization()
                // Setup QR secret after authorization
                appState.setupQRSecret()
            } catch {
                errorMessage = "Screen Time permission is required for Brick to work. Please enable it in Settings > Screen Time."
                showError = true
            }
            isRequestingPermission = false
        }
    }
    
    // MARK: - Steps
    
    private var welcomeStep: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.red.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 40,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                
                Image(systemName: "lock.rectangle.stack.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.red, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            VStack(spacing: 16) {
                Text("Welcome to Brick")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundStyle(.white)
                
                Text("Take control of your screen time by temporarily locking yourself out of distracting apps.")
                    .font(.system(size: 17))
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            Spacer()
        }
    }
    
    private var howItWorksStep: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 24) {
                Text("How It Works")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                
                VStack(alignment: .leading, spacing: 20) {
                    featureRow(
                        icon: "app.badge.fill",
                        color: .orange,
                        title: "Select Apps",
                        description: "Choose which apps to block"
                    )
                    
                    featureRow(
                        icon: "clock.fill",
                        color: .blue,
                        title: "Set Duration",
                        description: "Lock for up to 24 hours"
                    )
                    
                    featureRow(
                        icon: "qrcode",
                        color: .green,
                        title: "QR Unlock",
                        description: "Print a QR code to unlock early"
                    )
                    
                    featureRow(
                        icon: "exclamationmark.triangle.fill",
                        color: .yellow,
                        title: "5 Emergency Exits",
                        description: "For true emergencies only"
                    )
                }
                .padding(.horizontal, 32)
            }
            
            Spacer()
            Spacer()
        }
    }
    
    private var permissionStep: some View {
        VStack(spacing: 32) {
            Spacer()
            
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.blue.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 40,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)
                
                Image(systemName: "hourglass")
                    .font(.system(size: 80))
                    .foregroundStyle(.blue)
            }
            
            VStack(spacing: 16) {
                Text("Enable Screen Time")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                
                Text("Brick needs Screen Time access to block apps. This permission is required for the app to function.")
                    .font(.system(size: 17))
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            Spacer()
        }
    }
    
    private func featureRow(icon: String, color: Color, title: String, description: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.6))
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
        .environmentObject(ScreenTimeService.shared)
        .environmentObject(AppState.shared)
}

