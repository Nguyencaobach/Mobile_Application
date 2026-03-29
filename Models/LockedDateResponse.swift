import Foundation

// MARK: - Model Hứng Dữ Liệu Thời Gian
struct LockedInterval: Decodable, Sendable {
    let checkIn: String
    let checkOut: String
    
    // Biến phụ trợ chuyển String thành Date
    var checkInDate: Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.date(from: checkIn)
    }
    
    var checkOutDate: Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter.date(from: checkOut)
    }
    
    enum CodingKeys: String, CodingKey {
        case checkIn, checkOut
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.checkIn = try container.decodeIfPresent(String.self, forKey: .checkIn) ?? ""
        self.checkOut = try container.decodeIfPresent(String.self, forKey: .checkOut) ?? ""
    }
}
