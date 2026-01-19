import Foundation
import Security

/// Service for secure storage using iOS Keychain
class KeychainService {
    static let shared = KeychainService()
    
    private let serviceName = "com.brick.app"
    
    private init() {}
    
    // MARK: - Generic Codable Storage
    
    /// Save a Codable object to keychain
    func save<T: Codable>(_ item: T, key: String) {
        do {
            let data = try JSONEncoder().encode(item)
            save(data: data, key: key)
        } catch {
            print("KeychainService: Failed to encode item for key '\(key)': \(error)")
        }
    }
    
    /// Load a Codable object from keychain
    func load<T: Codable>(key: String) -> T? {
        guard let data = load(key: key) else { return nil }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("KeychainService: Failed to decode item for key '\(key)': \(error)")
            return nil
        }
    }
    
    /// Delete an item from keychain
    func delete(key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key
        ]
        
        SecItemDelete(query as CFDictionary)
    }
    
    // MARK: - Raw Data Storage
    
    private func save(data: Data, key: String) {
        // First, try to delete any existing item
        delete(key: key)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        
        if status != errSecSuccess {
            print("KeychainService: Failed to save data for key '\(key)': \(status)")
        }
    }
    
    private func load(key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess {
            return result as? Data
        } else if status != errSecItemNotFound {
            print("KeychainService: Failed to load data for key '\(key)': \(status)")
        }
        
        return nil
    }
    
    // MARK: - String Storage (for secrets)
    
    func saveString(_ value: String, key: String) {
        guard let data = value.data(using: .utf8) else { return }
        save(data: data, key: key)
    }
    
    func loadString(key: String) -> String? {
        guard let data = load(key: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    // MARK: - Utilities
    
    /// Check if a key exists in keychain
    func exists(key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName,
            kSecAttrAccount as String: key,
            kSecReturnData as String: false
        ]
        
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    /// Clear all items for this service
    func clearAll() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: serviceName
        ]
        
        SecItemDelete(query as CFDictionary)
    }
}

