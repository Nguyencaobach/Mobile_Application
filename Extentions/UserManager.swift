import Foundation

struct UserManager {
    private static let userKey = "current_logged_in_user"
    
    // Lưu thông tin lúc đăng nhập thành công
    static func saveUser(_ user: CustomerData) {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
        }
    }
    
    // Lấy thông tin ra để điền vào form đặt phòng
    static func getUser() -> CustomerData? {
        if let savedUserData = UserDefaults.standard.data(forKey: userKey),
           let decodedUser = try? JSONDecoder().decode(CustomerData.self, from: savedUserData) {
            return decodedUser
        }
        return nil
    }
}
