import SwiftUI
import UIKit
import Photos

struct QRSetupView: View {
    @State private var showSaveSuccess = false
    @State private var showSaveError = false
    @StateObject private var viewModel = QRSetupViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(red: 0.05, green: 0.05, blue: 0.1)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 32) {
                        // Header
                        headerSection
                        
                        // QR Code display
                        qrCodeSection
                        
                        // Instructions
                        instructionsSection
                        
                        // Action buttons
                        actionButtons
                        
                        // Regenerate option
                        regenerateSection
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 20)
                }
            }
            .navigationTitle("Unlock QR Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(.white)
                }
            }
            .toolbarBackground(Color(red: 0.05, green: 0.05, blue: 0.1), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .alert("Regenerate QR Code?", isPresented: $viewModel.showRegenerateConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Regenerate", role: .destructive) {
                    viewModel.regenerateQRCode()
                }
            } message: {
                Text("This will invalidate your current QR code. Make sure to print the new one!")
            }
            .sheet(isPresented: $viewModel.showShareSheet) {
                ShareSheet(items: viewModel.getShareItems())
            }
            .alert("Saved!", isPresented: $showSaveSuccess) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("QR code saved to your photo library.")
            }
            .alert("Could Not Save", isPresented: $showSaveError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Please allow photo library access in Settings.")
            }
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "qrcode")
                .font(.system(size: 40))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.green, .green.opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            
            Text("Your Unlock Code")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(.white)
            
            Text("Print this QR code and store it somewhere away from your phone")
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.6))
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - QR Code
    
    private var qrCodeSection: some View {
        VStack(spacing: 16) {
            if let qrImage = viewModel.qrCodeImage {
                // QR Code with frame
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.white)
                        .frame(width: 280, height: 280)
                    
                    Image(uiImage: qrImage)
                        .interpolation(.none)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 240, height: 240)
                }
                .shadow(color: .black.opacity(0.3), radius: 20, y: 10)
            } else if viewModel.isGenerating {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 280, height: 280)
                    
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                }
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 280, height: 280)
                    
                    VStack(spacing: 12) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 40))
                            .foregroundStyle(.orange)
                        
                        Text("Failed to generate QR code")
                            .font(.system(size: 14))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
            }
            
            // Created date
            if viewModel.hasQRSecret {
                Text("Created: \(viewModel.formattedCreatedDate)")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.4))
            }
        }
    }
    
    // MARK: - Instructions
    
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("IMPORTANT")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.orange)
                .tracking(1)
            
            VStack(alignment: .leading, spacing: 12) {
                instructionRow(number: 1, text: "Print this QR code or save it to another device")
                instructionRow(number: 2, text: "Store it somewhere inconvenient (at work, in a drawer, with a friend)")
                instructionRow(number: 3, text: "When bricked, scan this code to unlock your phone")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.orange.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private func instructionRow(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.orange)
                .frame(width: 22, height: 22)
                .background(Color.orange.opacity(0.2))
                .clipShape(Circle())
            
            Text(text)
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.8))
        }
    }
    
    // MARK: - Action Buttons
    
    private var actionButtons: some View {
        VStack(spacing: 12) {
            // Share/Print button
            Button {
                viewModel.shareQRCode()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 18))
                    Text("Share / Print QR Code")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    LinearGradient(
                        colors: [.green, .green.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(viewModel.printableImage == nil)
            
            // Save to Photos button
            Button {
                saveToPhotos()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 18))
                    Text("Save to Photos")
                        .font(.system(size: 16, weight: .semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Color.white.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
            }
            .disabled(viewModel.printableImage == nil)
        }
    }
    
    // MARK: - Regenerate Section
    
    private var regenerateSection: some View {
        VStack(spacing: 8) {
            Button {
                viewModel.confirmRegenerate()
            } label: {
                Text("Regenerate QR Code")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.red.opacity(0.8))
            }
            
            Text("This will invalidate your current code")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.3))
        }
        .padding(.top, 8)
    }
    
    // MARK: - Actions
    
    private func saveToPhotos() {
        guard let image = viewModel.printableImage else { return }
        
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            DispatchQueue.main.async {
                if status == .authorized || status == .limited {
                    PHPhotoLibrary.shared().performChanges {
                        PHAssetCreationRequest.creationRequestForAsset(from: image)
                    } completionHandler: { success, error in
                        DispatchQueue.main.async {
                            if success {
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.success)
                                showSaveSuccess = true
                            } else {
                                showSaveError = true
                            }
                        }
                    }
                } else {
                    showSaveError = true
                }
            }
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: items,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    QRSetupView()
        .environmentObject(AppState.shared)
}

