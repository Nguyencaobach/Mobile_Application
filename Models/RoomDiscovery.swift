import Foundation

// MARK: - 1. Model Loại Phòng (Cha)
struct RoomDiscoveryType: Decodable, Identifiable, Sendable {
    let id: String
    let name: String
    let description: String?
    let hourlyPrice: Double
    let dailyPrice: Double
    // ĐÂY LÀ ĐIỂM QUAN TRỌNG: Mảng chứa sẵn danh sách các phòng chi tiết
    let rooms: [RoomDetail]
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, hourlyPrice, dailyPrice, rooms
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.name = try container.decodeIfPresent(String.self, forKey: .name) ?? "Không xác định"
        self.description = try container.decodeIfPresent(String.self, forKey: .description)
        self.hourlyPrice = try container.decode(Double.self, forKey: .hourlyPrice)
        self.dailyPrice = try container.decode(Double.self, forKey: .dailyPrice)
        // Giải mã mảng rooms đi kèm
        self.rooms = try container.decodeIfPresent([RoomDetail].self, forKey: .rooms) ?? []
    }
}

// MARK: - 2. Model Phòng Chi Tiết (Con)
struct RoomDetail: Decodable, Identifiable, Sendable {
    let id: String
    let roomNumber: String
    let status: String
    let floor: Int?
    let notes: String?
    let capacity: Int?
    let bedType: String?
    let roomSize: Int?
    let viewType: String?
    let amenities: [String]?
    let roomImgUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id, roomNumber, status, floor, notes, capacity, bedType, roomSize, viewType, amenities, roomImgUrl
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.roomNumber = try container.decodeIfPresent(String.self, forKey: .roomNumber) ?? "Chưa có số"
        self.status = try container.decodeIfPresent(String.self, forKey: .status) ?? "unknown"
        
        // Hứng thêm các trường chi tiết để chuẩn bị cho màn hình thứ 3 (Nội dung phòng)
        self.floor = try container.decodeIfPresent(Int.self, forKey: .floor)
        self.notes = try container.decodeIfPresent(String.self, forKey: .notes)
        self.capacity = try container.decodeIfPresent(Int.self, forKey: .capacity)
        self.bedType = try container.decodeIfPresent(String.self, forKey: .bedType)
        self.roomSize = try container.decodeIfPresent(Int.self, forKey: .roomSize)
        self.viewType = try container.decodeIfPresent(String.self, forKey: .viewType)
        self.amenities = try container.decodeIfPresent([String].self, forKey: .amenities)
        self.roomImgUrl = try container.decodeIfPresent(String.self, forKey: .roomImgUrl)
    }
}
