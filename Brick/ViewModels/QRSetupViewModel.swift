import Foundation
import SwiftUI
import UIKit

/// ViewModel for QR Setup screen
@MainActor
class QRSetupViewModel: ObservableObject {
    @Published var qrCodeImage: UIImage?
    @Published var printableImage: UIImage?
    @Published var isGenerating = false
    @Published var showShareSheet = false
    @Published var showRegenerateConfirmation = false
    @Published var errorMessage: String?
    
    private let appState: AppState
    private let qrCodeService: QRCodeService
    
    var hasQRSecret: Bool {
        appState.qrSecret != nil
    }
    
    var secretCreatedDate: Date? {
        appState.qrSecret?.createdAt
    }
    
    var formattedCreatedDate: String {
        guard let date = secretCreatedDate else { return "Not generated" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    init(appState: AppState = .shared, qrCodeService: QRCodeService = .shared) {
        self.appState = appState
        self.qrCodeService = qrCodeService
        
        generateQRCode()
    }
    
    // MARK: - Actions
    
    func generateQRCode() {
        isGenerating = true
        defer { isGenerating = false }
        
        // Ensure we have a secret
        if appState.qrSecret == nil {
            appState.setupQRSecret()
        }
        
        guard let secret = appState.qrSecret else {
            errorMessage = "Failed to generate QR secret"
            return
        }
        
        // Generate display QR code
        qrCodeImage = qrCodeService.generateQRCode(for: secret, size: CGSize(width: 250, height: 250))
        
        // Generate printable version
        printableImage = qrCodeService.generatePrintableQRCode(for: secret)
    }
    
    func regenerateQRCode() {
        appState.regenerateQRSecret()
        generateQRCode()
    }
    
    func confirmRegenerate() {
        showRegenerateConfirmation = true
    }
    
    func shareQRCode() {
        guard printableImage != nil else { return }
        showShareSheet = true
    }
    
    func getShareItems() -> [Any] {
        var items: [Any] = []
        
        if let image = printableImage {
            items.append(image)
        }
        
        items.append("Brick Unlock QR Code - Keep this in a safe place away from your phone!")
        
        return items
    }
}

