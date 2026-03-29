import Foundation

// MARK: - Model Hứng Dữ Liệu Xác Thực & Thanh Toán
struct ValidationResponseData: Decodable, Sendable {
    let bookingCode: String?
    let orderCode: Int      // 👉 THÊM BIẾN NÀY ĐỂ HỨNG MÃ
    let duration: Int
    let totalAmount: Double
    let depositAmount: Double
    let qrCode: String?
    let checkoutUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case bookingCode
        case orderCode
        case duration
        case totalAmount
        case depositAmount
        case qrCode
        case checkoutUrl
    }
    
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        // Hứng mã orderCode từ Backend (Mặc định là 0 nếu thiếu)
        self.bookingCode = try container.decodeIfPresent(String.self, forKey: .bookingCode)
        self.orderCode = try container.decodeIfPresent(Int.self, forKey: .orderCode) ?? 0
        
        self.duration = try container.decodeIfPresent(Int.self, forKey: .duration) ?? 0
        self.totalAmount = try container.decodeIfPresent(Double.self, forKey: .totalAmount) ?? 0.0
        self.depositAmount = try container.decodeIfPresent(Double.self, forKey: .depositAmount) ?? 0.0
        
        self.qrCode = try container.decodeIfPresent(String.self, forKey: .qrCode)
        self.checkoutUrl = try container.decodeIfPresent(String.self, forKey: .checkoutUrl)
    }
}
