import SwiftUI
import FamilyControls

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.05, blue: 0.12),
                        Color(red: 0.1, green: 0.08, blue: 0.18)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        headerSection
                        
                        // Status Card
                        statusCard
                        
                        // Profile Selection
                        profileSelectionCard
                        
                        // Duration Picker
                        durationCard
                        
                        // Brick Button
                        brickButton
                        
                        // Bottom info
                        infoSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showQRSetup()
                    } label: {
                        Image(systemName: "qrcode")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .sheet(isPresented: $viewModel.isShowingProfiles) {
                ProfilesView()
            }
            .sheet(isPresented: $viewModel.isShowingQRSetup) {
                QRSetupView()
            }
            .alert("Brick Your Phone?", isPresented: $viewModel.isShowingBrickConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Brick It", role: .destructive) {
                    Task {
                        await viewModel.brickPhone()
                    }
                }
            } message: {
                if let profile = viewModel.selectedProfile {
                    Text("You're about to lock yourself out using \"\(profile.name)\" for \(viewModel.formattedDuration). You'll need your QR code or an emergency exit to unlock early.")
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred.")
            }
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("BRICK")
                .font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.white, .white.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            Text("Take control of your screen time")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.top, 20)
    }
    
    // MARK: - Status Card
    
    private var statusCard: some View {
        HStack(spacing: 16) {
            // Status indicator
            Circle()
                .fill(Color.green)
                .frame(width: 12, height: 12)
                .shadow(color: .green.opacity(0.5), radius: 6)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Phone is FREE")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                
                Text("\(viewModel.emergencyExitsRemaining) emergency exits remaining")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.5))
            }
            
            Spacer()
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Profile Selection Card
    
    private var profileSelectionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "square.stack.3d.up.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.orange)
                
                Text("Blocking Profile")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                
                Spacer()
                
                if let profile = viewModel.selectedProfile {
                    Text("\(profile.itemCount) apps")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.orange)
                }
            }
            
            Button {
                viewModel.showProfiles()
            } label: {
                HStack(spacing: 14) {
                    if let profile = viewModel.selectedProfile {
                        // Selected profile display
                        ZStack {
                            Circle()
                                .fill(Color(hex: profile.colorHex).opacity(0.2))
                                .frame(width: 44, height: 44)
                            
                            Image(systemName: profile.iconName)
                                .font(.system(size: 20))
                                .foregroundStyle(Color(hex: profile.colorHex))
                        }
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(profile.name)
                                .font(.system(size: 16, weight: .medium))
                                .foregroundStyle(.white)
                            
                            Text("Tap to change")
                                .font(.system(size: 12))
                                .foregroundStyle(.white.opacity(0.4))
                        }
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 24))
                            .foregroundStyle(.white.opacity(0.3))
                        
                        Text("Select or create a profile")
                            .font(.system(size: 15))
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.3))
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.05))
                )
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Duration Card
    
    private var durationCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "clock.fill")
                    .font(.system(size: 20))
                    .foregroundStyle(.blue)
                
                Text("Duration")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                
                Spacer()
                
                Text(viewModel.formattedDuration)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.blue)
            }
            
            DurationPickerView(
                selectedPreset: $viewModel.selectedDuration,
                customDuration: $viewModel.customDuration
            )
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
        )
    }
    
    // MARK: - Brick Button
    
    private var brickButton: some View {
        Button {
            viewModel.confirmBrick()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 20, weight: .semibold))
                
                Text("BRICK MY PHONE")
                    .font(.system(size: 17, weight: .bold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(
                    colors: viewModel.hasProfileSelected 
                        ? [Color.red.opacity(0.9), Color.red.opacity(0.7)]
                        : [Color.gray.opacity(0.5), Color.gray.opacity(0.3)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .shadow(color: viewModel.hasProfileSelected ? .red.opacity(0.3) : .clear, radius: 12, y: 4)
        }
        .disabled(!viewModel.hasProfileSelected)
        .padding(.top, 8)
    }
    
    // MARK: - Info Section
    
    private var infoSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle")
                    .font(.system(size: 14))
                Text("Maximum lock duration: 24 hours")
                    .font(.system(size: 13))
            }
            .foregroundStyle(.white.opacity(0.4))
            
            HStack(spacing: 8) {
                Image(systemName: "qrcode")
                    .font(.system(size: 14))
                Text("Set up your unlock QR code before bricking")
                    .font(.system(size: 13))
            }
            .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.top, 8)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppState.shared)
        .environmentObject(ScreenTimeService.shared)
}
