import Foundation

// MARK: - LocalGuide
struct LocalGuide: Decodable, Sendable {
    let id: String
    let name: String
    let category: String
    let latitude: Double
    let longitude: Double
    let address: String?
    let description: String?
    let imageUrl: String?
    let createdAt: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case category
        case latitude
        case longitude
        case address
        case description
        case imageUrl = "imageUrl" // Backend trả về camelCase rồi nên ta map thẳng
        case createdAt = "createdAt"
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(String.self, forKey: .id) ?? ""
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.category = try container.decodeIfPresent(String.self, forKey: .category) ?? ""
        self.latitude = try container.decodeIfPresent(Double.self, forKey: .latitude) ?? 0.0
        self.longitude = try container.decodeIfPresent(Double.self, forKey: .longitude) ?? 0.0
        self.address = try container.decodeIfPresent(String.self, forKey: .address)
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.imageUrl = try container.decodeIfPresent(String.self, forKey: .imageUrl)
        self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
    }
    
    // Hàm phụ trợ để dịch mã Category sang Tiếng Việt hiển thị lên UI
    var categoryNameVN: String {
        switch category {
        case "RESTAURANT": return "🍽️ Nhà hàng / Quán ăn"
        case "CONVENIENCE_STORE": return "🏪 Cửa hàng tiện lợi"
        case "TRANSPORT": return "🚌 Trạm xe / Thuê xe"
        case "ATTRACTION": return "📸 Điểm tham quan"
        default: return "📍 Địa điểm khác"
        }
    }
}
