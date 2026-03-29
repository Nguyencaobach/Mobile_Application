import Foundation

// MARK: - APIResponse
struct APIResponse<T: Decodable & Sendable>: Decodable, Sendable {
    let success: Bool
    let message: String?
    let data: T?
    
    enum CodingKeys: String, CodingKey {
        case success, message, data
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.success = try container.decode(Bool.self, forKey: .success)
        self.message = try container.decodeIfPresent(String.self, forKey: .message)
        self.data = try container.decodeIfPresent(T.self, forKey: .data)
    }
}

// MARK: - CustomerData
// 🔥 1. Đổi Decodable thành Codable
struct CustomerData: Codable, Sendable {
    let customerId: String
    let username: String
    let fullName: String
    let email: String?
    let dateOfBirth: String?
    let address: String?
    let phoneNumber: String?
    let avatarUrl: String?
    let createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case customerId, username, fullName, email, dateOfBirth, address, phoneNumber, avatarUrl, createdAt
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.customerId = try container.decode(String.self, forKey: .customerId)
        self.username = try container.decode(String.self, forKey: .username)
        self.fullName = try container.decode(String.self, forKey: .fullName)
        self.email = try container.decodeIfPresent(String.self, forKey: .email)
        self.dateOfBirth = try container.decodeIfPresent(String.self, forKey: .dateOfBirth)
        self.address = try container.decodeIfPresent(String.self, forKey: .address)
        self.phoneNumber = try container.decodeIfPresent(String.self, forKey: .phoneNumber)
        self.avatarUrl = try container.decodeIfPresent(String.self, forKey: .avatarUrl)
        self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
    }
    
    // 🔥 2. THÊM HÀM NÀY VÀO ĐỂ HỖ TRỢ LƯU VÀO USERDEFAULTS (ENCODE)
    nonisolated func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(customerId, forKey: .customerId)
        try container.encode(username, forKey: .username)
        try container.encode(fullName, forKey: .fullName)
        try container.encodeIfPresent(email, forKey: .email)
        try container.encodeIfPresent(dateOfBirth, forKey: .dateOfBirth)
        try container.encodeIfPresent(address, forKey: .address)
        try container.encodeIfPresent(phoneNumber, forKey: .phoneNumber)
        try container.encodeIfPresent(avatarUrl, forKey: .avatarUrl)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
    }
}
