import Foundation

/// The secret used for QR code generation and validation
struct QRSecret: Codable, Equatable {
    /// The unique secret string (32 characters)
    let secret: String
    
    /// When the secret was created
    let createdAt: Date
    
    /// Length of the secret string
    static let secretLength = 32
    
    /// Prefix added to QR data for validation
    static let qrPrefix = "BRICK:"
    
    /// Generate a new random secret
    static func generate() -> QRSecret {
        let characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789"
        let secret = String((0..<secretLength).map { _ in characters.randomElement()! })
        return QRSecret(secret: secret, createdAt: Date())
    }
    
    /// The full QR code data including prefix
    var qrCodeData: String {
        "\(Self.qrPrefix)\(secret)"
    }
    
    /// Validate a scanned QR code against this secret
    /// - Parameter scannedData: The raw data from QR scan
    /// - Returns: true if the scanned data matches this secret
    func validate(scannedData: String) -> Bool {
        // Check if it has the correct prefix
        guard scannedData.hasPrefix(Self.qrPrefix) else { return false }
        
        // Extract the secret portion
        let scannedSecret = String(scannedData.dropFirst(Self.qrPrefix.count))
        
        // Compare using constant-time comparison to prevent timing attacks
        return constantTimeCompare(secret, scannedSecret)
    }
    
    /// Constant-time string comparison to prevent timing attacks
    private func constantTimeCompare(_ a: String, _ b: String) -> Bool {
        guard a.count == b.count else { return false }
        
        var result: UInt8 = 0
        for (charA, charB) in zip(a.utf8, b.utf8) {
            result |= charA ^ charB
        }
        return result == 0
    }
}

