import SwiftUI

struct LockScreenView: View {
    @StateObject private var viewModel = LockScreenViewModel()
    @State private var pulseAnimation = false
    
    var body: some View {
        ZStack {
            // Dark background with subtle pattern
            backgroundView
            
            VStack(spacing: 0) {
                Spacer()
                
                // Lock icon with pulse
                lockIconSection
                
                Spacer()
                    .frame(height: 40)
                
                // Timer display
                timerSection
                
                Spacer()
                
                // Unlock options
                unlockOptionsSection
                
                Spacer()
                    .frame(height: 50)
            }
            .padding(.horizontal, 24)
        }
        .sheet(isPresented: $viewModel.isShowingScanner) {
            QRScannerView(
                onCodeScanned: { code in
                    Task {
                        await viewModel.handleScannedCode(code)
                    }
                },
                onCancel: {
                    viewModel.hideScanner()
                }
            )
        }
        .alert("Use Emergency Exit?", isPresented: $viewModel.isShowingEmergencyConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Use Exit (\(viewModel.emergencyExitsRemaining) left)", role: .destructive) {
                Task {
                    await viewModel.useEmergencyExit()
                }
            }
        } message: {
            Text("Emergency exits are limited and cannot be restored. You have \(viewModel.emergencyExitsRemaining) remaining. Use wisely!")
        }
        .overlay {
            if let result = viewModel.scanResult {
                scanResultOverlay(result)
            }
        }
    }
    
    // MARK: - Background
    
    private var backgroundView: some View {
        ZStack {
            Color.black
            
            // Subtle gradient overlay
            RadialGradient(
                colors: [
                    Color.red.opacity(0.15),
                    Color.black
                ],
                center: .top,
                startRadius: 100,
                endRadius: 500
            )
            
            // Grid pattern
            GeometryReader { geo in
                Path { path in
                    let gridSize: CGFloat = 30
                    for x in stride(from: 0, to: geo.size.width, by: gridSize) {
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: geo.size.height))
                    }
                    for y in stride(from: 0, to: geo.size.height, by: gridSize) {
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                }
                .stroke(Color.white.opacity(0.02), lineWidth: 0.5)
            }
        }
        .ignoresSafeArea()
    }
    
    // MARK: - Lock Icon
    
    private var lockIconSection: some View {
        ZStack {
            // Outer pulse ring
            Circle()
                .stroke(Color.red.opacity(0.3), lineWidth: 2)
                .frame(width: 160, height: 160)
                .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                .opacity(pulseAnimation ? 0 : 0.5)
            
            // Inner glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color.red.opacity(0.3), Color.clear],
                        center: .center,
                        startRadius: 40,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)
            
            // Lock icon
            Image(systemName: "lock.fill")
                .font(.system(size: 64, weight: .medium))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.red, .red.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: false)) {
                pulseAnimation = true
            }
        }
    }
    
    // MARK: - Timer
    
    private var timerSection: some View {
        VStack(spacing: 16) {
            Text("PHONE BRICKED")
                .font(.system(size: 14, weight: .bold, design: .monospaced))
                .foregroundStyle(.red.opacity(0.8))
                .tracking(4)
            
            Text(viewModel.formattedRemainingTime)
                .font(.system(size: 72, weight: .thin, design: .monospaced))
                .foregroundStyle(.white)
                .monospacedDigit()
            
            Text("remaining")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white.opacity(0.4))
            
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 4)
                    
                    RoundedRectangle(cornerRadius: 2)
                        .fill(
                            LinearGradient(
                                colors: [.red, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * viewModel.progress, height: 4)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 40)
            .padding(.top, 8)
        }
    }
    
    // MARK: - Unlock Options
    
    private var unlockOptionsSection: some View {
        VStack(spacing: 16) {
            // Scan QR button
            Button {
                viewModel.showScanner()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "qrcode.viewfinder")
                        .font(.system(size: 22))
                    
                    Text("Scan QR to Unlock")
                        .font(.system(size: 17, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
            }
            
            // Emergency exit button
            if viewModel.hasEmergencyExits {
                Button {
                    viewModel.showEmergencyConfirmation()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 14))
                        
                        Text("Emergency Exit")
                            .font(.system(size: 14, weight: .medium))
                        
                        Text("(\(viewModel.emergencyExitsRemaining) left)")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .foregroundStyle(.white.opacity(0.6))
                    .padding(.vertical, 12)
                }
            } else {
                Text("No emergency exits remaining")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.3))
                    .padding(.vertical, 12)
            }
        }
    }
    
    // MARK: - Scan Result Overlay
    
    private func scanResultOverlay(_ result: ScanResult) -> some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: result.isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(result.isSuccess ? .green : .red)
                
                Text(result.message)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                
                if !result.isSuccess {
                    Button("Try Again") {
                        viewModel.clearScanResult()
                        viewModel.showScanner()
                    }
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Color.white.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(40)
        }
        .onAppear {
            if result.isSuccess {
                // Auto-dismiss on success
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    viewModel.clearScanResult()
                }
            }
        }
        .onTapGesture {
            if !result.isSuccess {
                viewModel.clearScanResult()
            }
        }
    }
}

#Preview {
    LockScreenView()
        .environmentObject(AppState.shared)
}

