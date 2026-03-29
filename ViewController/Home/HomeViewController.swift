import UIKit

class HomeViewController: UIViewController {

    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var BannerRoomType: UIImageView!
    
    // Khai báo một biến để chứa dữ liệu User được truyền sang
    var currentUser: CustomerData?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.hideNewKeyboardWhenTappedAround()
        
        // Gọi hàm setup giao diện Search Bar
        setupSearchBarAppearance()
        BannerRoomType.roundCorners(radius: 10)
        BannerRoomType.addBorder(color: .white, width: 1.5)

        // Kiểm tra xem dữ liệu đã qua thành công chưa
        if let user = currentUser {
            print("🎉 Chào mừng đến Home: \(user.fullName)")
            print("📧 Email: \(user.email ?? "Không có")")
            print("🔑 ID của user: \(user.customerId)")
            
            // Từ đây bạn có thể dùng user.customerId để gọi các API khác
        }
    }
    
    // Hàm chuyên dùng để trang trí Search Bar
    func setupSearchBarAppearance() {
        // --- 1. TÙY CHỈNH NỀN & VIỀN NGOÀI ---
        // Xoá hình nền mặc định đi thì mới set màu viền chuẩn được
        searchBar.backgroundImage = UIImage()
        searchBar.backgroundColor = .color // Màu nền của toàn bộ khung search
        searchBar.barTintColor = .black    // Màu của thanh bar
        
        // --- 2. TÙY CHỈNH Ô NHẬP CHỮ (Dùng cho iOS 13+) ---
        let textField = searchBar.searchTextField
        
        // Màu nền của phần ô màu trắng bên trong
        textField.backgroundColor = .white
        
        // Màu chữ khi người dùng gõ phím
        textField.textColor = .black
        
        // --- 3. TÙY CHỈNH ICON KÍNH LÚP ---
        if let leftView = textField.leftView as? UIImageView {
            leftView.tintColor = .black // Đổi màu kính lúp thành đen
        }
        
        // --- 4. TÙY CHỈNH CHỮ MỜ (PLACEHOLDER) ---
        // Lấy lại chữ đã cài bên Storyboard (nếu không có thì mặc định là "Tìm kiếm...")
        let placeholderText = textField.placeholder ?? "Tìm kiếm..."
        
        // Đổi màu chữ mờ thành màu xám (hoặc đổi .gray thành màu bạn thích)
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholderText,
            attributes: [.foregroundColor: UIColor.gray]
        )
        
        // --- 5. TẠO VIỀN BAO QUANH Ô NHẬP CHỮ ---
        textField.layer.borderWidth = 1.0 // Độ dày của viền (bạn có thể tăng lên 2.0 nếu muốn viền đậm hơn)
        textField.layer.borderColor = UIColor.black.cgColor // Màu viền (nhớ phải có .cgColor)
        textField.layer.cornerRadius = 8.0 // (Tùy chọn) Bo góc cho viền mềm mại hơn
        textField.clipsToBounds = true
    }
    
    // MARK: - Mở ứng dụng Zalo để chat với Quản lý
    @IBAction func chatWithManagerTapped(_ sender: UIButton) {
        // Thay số này bằng số điện thoại Zalo của Quản lý khách sạn
        // (Có thể viết đầu số 0 hoặc 84 đều được, VD: "0912345678" hoặc "84912345678")
        let managerPhoneNumber = "0948047037"
        
        // Tạo đường link chuẩn của Zalo
        let zaloURLString = "https://zalo.me/\(managerPhoneNumber)"
        
        if let url = URL(string: zaloURLString) {
            // Gọi iOS mở đường link này lên
            UIApplication.shared.open(url, options: [:]) { success in
                if !success {
                    // Nếu vì lý do gì đó mà iOS từ chối mở (rất hiếm khi xảy ra)
                    self.showAlert(title: "Lỗi", message: "Không thể kết nối đến Zalo lúc này.")
                }
            }
        }
    }
    
    // Hàm hiển thị thông báo phụ trợ (nếu file của bạn chưa có)
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - 1. Gọi xe Grab (Tự nhận vị trí hiện tại)
    @IBAction func openGrabTapped(_ sender: UIButton) {
        let grabScheme = "grab://"
        // Link tải Grab nếu khách chưa cài
        let appStoreLink = "https://apps.apple.com/vn/app/grab/id469840296"
        
        if let grabURL = URL(string: grabScheme), UIApplication.shared.canOpenURL(grabURL) {
            // Máy có cài Grab -> Mở thẳng Grab (Nó sẽ tự định vị GPS điểm đón)
            UIApplication.shared.open(grabURL, options: [:], completionHandler: nil)
        } else {
            // Máy chưa cài Grab -> Chuyển hướng sang App Store bắt tải
            if let storeURL = URL(string: appStoreLink) {
                UIApplication.shared.open(storeURL, options: [:], completionHandler: nil)
            }
        }
    }
    
    // MARK: - 2. Mở App Thời tiết mặc định của iPhone
    @IBAction func openWeatherTapped(_ sender: UIButton) {
        let weatherScheme = "weather://"
        
        if let weatherURL = URL(string: weatherScheme), UIApplication.shared.canOpenURL(weatherURL) {
            // Mở thẳng App Thời Tiết
            UIApplication.shared.open(weatherURL, options: [:], completionHandler: nil)
        } else {
            showAlert(title: "Thông báo", message: "Không tìm thấy ứng dụng Thời tiết mặc định trên thiết bị của bạn.")
        }
    }
    
    // MARK: - Gọi điện thoại trực tiếp cho Quản lý / Lễ tân
    @IBAction func callAdminTapped(_ sender: UIButton) {
        // Thay bằng số điện thoại hotline của khách sạn
        // (Lưu ý: Viết liền không khoảng trắng, VD: "0912345678")
        let adminPhoneNumber = "0948047037"
        
        // Tạo đường link chuẩn của Apple để gọi điện
        let phoneURLString = "tel://\(adminPhoneNumber)"
        
        if let phoneURL = URL(string: phoneURLString) {
            // Kiểm tra xem máy có chức năng gọi điện không (iPad Wifi sẽ không gọi được)
            if UIApplication.shared.canOpenURL(phoneURL) {
                UIApplication.shared.open(phoneURL, options: [:], completionHandler: nil)
            } else {
                // Hiển thị báo lỗi nếu máy không gọi được
                showAlert(title: "Không hỗ trợ", message: "Thiết bị của bạn không hỗ trợ chức năng gọi điện thoại.")
            }
        }
    }

}
