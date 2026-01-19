import Foundation
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import AVFoundation

/// Service for QR code generation and scanning
class QRCodeService {
    static let shared = QRCodeService()
    
    private let context = CIContext()
    
    private init() {}
    
    // MARK: - QR Code Generation
    
    /// Generate a QR code image from a string
    /// - Parameters:
    ///   - string: The data to encode
    ///   - size: The desired output size
    /// - Returns: A UIImage of the QR code, or nil if generation failed
    func generateQRCode(from string: String, size: CGSize = CGSize(width: 300, height: 300)) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "H" // High error correction
        
        guard let ciImage = filter.outputImage else {
            print("QRCodeService: Failed to generate QR code image")
            return nil
        }
        
        // Scale the image to the desired size
        let scaleX = size.width / ciImage.extent.width
        let scaleY = size.height / ciImage.extent.height
        let transform = CGAffineTransform(scaleX: scaleX, y: scaleY)
        let scaledImage = ciImage.transformed(by: transform)
        
        // Convert to UIImage
        guard let cgImage = context.createCGImage(scaledImage, from: scaledImage.extent) else {
            print("QRCodeService: Failed to create CGImage")
            return nil
        }
        
        return UIImage(cgImage: cgImage)
    }
    
    /// Generate a QR code for a QRSecret
    /// - Parameter secret: The QRSecret to encode
    /// - Returns: A UIImage of the QR code
    func generateQRCode(for secret: QRSecret, size: CGSize = CGSize(width: 300, height: 300)) -> UIImage? {
        return generateQRCode(from: secret.qrCodeData, size: size)
    }
    
    /// Generate a printable QR code with padding and label
    func generatePrintableQRCode(for secret: QRSecret) -> UIImage? {
        guard let qrImage = generateQRCode(for: secret, size: CGSize(width: 400, height: 400)) else {
            return nil
        }
        
        // Create a larger canvas with padding
        let padding: CGFloat = 60
        let labelHeight: CGFloat = 80
        let totalSize = CGSize(
            width: qrImage.size.width + padding * 2,
            height: qrImage.size.height + padding * 2 + labelHeight
        )
        
        let renderer = UIGraphicsImageRenderer(size: totalSize)
        
        return renderer.image { ctx in
            // White background
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: totalSize))
            
            // Draw QR code
            let qrRect = CGRect(
                x: padding,
                y: padding,
                width: qrImage.size.width,
                height: qrImage.size.height
            )
            qrImage.draw(in: qrRect)
            
            // Draw label
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .center
            
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 24),
                .foregroundColor: UIColor.black,
                .paragraphStyle: paragraphStyle
            ]
            
            let subtitleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 14),
                .foregroundColor: UIColor.darkGray,
                .paragraphStyle: paragraphStyle
            ]
            
            let titleRect = CGRect(
                x: 0,
                y: qrRect.maxY + 15,
                width: totalSize.width,
                height: 30
            )
            "BRICK UNLOCK CODE".draw(in: titleRect, withAttributes: titleAttrs)
            
            let subtitleRect = CGRect(
                x: 0,
                y: titleRect.maxY + 5,
                width: totalSize.width,
                height: 20
            )
            "Scan to unlock your phone".draw(in: subtitleRect, withAttributes: subtitleAttrs)
        }
    }
}

// MARK: - QR Code Scanner Delegate

protocol QRCodeScannerDelegate: AnyObject {
    func didScanQRCode(_ code: String)
    func didFailWithError(_ error: Error)
}

/// Camera-based QR code scanner
class QRCodeScanner: NSObject {
    weak var delegate: QRCodeScannerDelegate?
    
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    var isRunning: Bool {
        captureSession?.isRunning ?? false
    }
    
    func setupScanner(in view: UIView) throws {
        let session = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else {
            throw QRScannerError.noCameraAvailable
        }
        
        let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        
        if session.canAddInput(videoInput) {
            session.addInput(videoInput)
        } else {
            throw QRScannerError.inputFailed
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if session.canAddOutput(metadataOutput) {
            session.addOutput(metadataOutput)
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        } else {
            throw QRScannerError.outputFailed
        }
        
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.frame = view.layer.bounds
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        
        self.captureSession = session
        self.previewLayer = previewLayer
    }
    
    func startScanning() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.captureSession?.startRunning()
        }
    }
    
    func stopScanning() {
        captureSession?.stopRunning()
    }
    
    func updatePreviewFrame(_ frame: CGRect) {
        previewLayer?.frame = frame
    }
}

// MARK: - AVCaptureMetadataOutputObjectsDelegate

extension QRCodeScanner: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              metadataObject.type == .qr,
              let stringValue = metadataObject.stringValue else {
            return
        }
        
        // Stop scanning after successful read
        stopScanning()
        
        // Haptic feedback
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
        
        delegate?.didScanQRCode(stringValue)
    }
}

// MARK: - Errors

enum QRScannerError: LocalizedError {
    case noCameraAvailable
    case inputFailed
    case outputFailed
    case permissionDenied
    
    var errorDescription: String? {
        switch self {
        case .noCameraAvailable:
            return "No camera available on this device."
        case .inputFailed:
            return "Failed to set up camera input."
        case .outputFailed:
            return "Failed to set up QR code detection."
        case .permissionDenied:
            return "Camera permission is required to scan QR codes."
        }
    }
}

