import UIKit
import LocalAuthentication
import Alamofire
// import ProgressHUD

// MARK: - Struct phụ trợ để hứng dữ liệu trả về từ API Upload
struct UploadAvatarData: Decodable, Sendable {
    let avatarUrl: String
    
    enum CodingKeys: String, CodingKey {
        case avatarUrl
    }
    
    // Đánh dấu nonisolated giống hệt bài học cũ để Alamofire giải mã mượt mà
    nonisolated init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.avatarUrl = try container.decodeIfPresent(String.self, forKey: .avatarUrl) ?? ""
    }
}

class ProfileViewController: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {

    // MARK: - Outlets
    @IBOutlet weak var avatarImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    @IBOutlet weak var faceIDSwitch: UISwitch!
    
    // ĐÃ XÓA: @IBOutlet weak var changeAvatarButton (Vì không cần nút nữa)

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Hồ sơ cá nhân"
        
        // Cấu hình bo tròn cho ảnh đại diện
        avatarImageView.makeRounded()
        
        // 👉 YÊU CẦU 2: Gắn cảm biến chạm vào thẳng Hình Ảnh
        setupAvatarTapGesture()
        
        // Kiểm tra xem khách đã bật Face ID trước đó chưa để bật công tắc
        let isFaceIDEnabled = UserDefaults.standard.bool(forKey: "isFaceIDEnabled")
        faceIDSwitch.isOn = isFaceIDEnabled
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        loadUserData()
    }

    // Thiết lập cảm biến chạm cho ảnh đại diện
    private func setupAvatarTapGesture() {
        // Bắt buộc phải bật dòng này thì ImageView mới nhận cú click
        avatarImageView.isUserInteractionEnabled = true
        
        // Tạo cảm biến chạm và gọi hàm openAvatarMenu khi bị chạm
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(openAvatarMenu))
        avatarImageView.addGestureRecognizer(tapGesture)
    }

    // MARK: - 1. Hiển thị thông tin & Ảnh
    private func loadUserData() {
        // Mở két sắt lôi Tên, SĐT, Email ra
        let fullName = UserDefaults.standard.string(forKey: "loggedInCustomerName") ?? "Khách hàng"
        let email = UserDefaults.standard.string(forKey: "loggedInCustomerEmail") ?? "Chưa cập nhật email"
        let phone = UserDefaults.standard.string(forKey: "loggedInCustomerPhone") ?? "Chưa cập nhật SĐT"
        
        // 👉 YÊU CẦU 1: Hiển thị chữ "Xin chào " kèm tên khách hàng
        nameLabel.text = "Tên khách hàng: \(fullName)"
        emailLabel.text = "Email: \(email)"
        phoneLabel.text = "Phone: \(phone)"
        
        // Lấy link ảnh từ két sắt để tải về
        let avatarPath = UserDefaults.standard.string(forKey: "loggedInCustomerAvatar") ?? ""
        
        if !avatarPath.isEmpty {
            // Nhớ dùng thư mục /avatar/ của bạn
            var fullImageUrl = avatarPath
            if !fullImageUrl.hasPrefix("http") {
                let domain = APIConfiguration.baseURL.replacingOccurrences(of: "/api/v1", with: "")
                fullImageUrl = domain + avatarPath
            }
            
            avatarImageView.loadImage(from: fullImageUrl, placeholder: UIImage(named: "default_avatar"))
        } else {
            avatarImageView.image = UIImage(named: "default_avatar")
        }
    }

    // MARK: - 2. Xử lý Nút Bật/Tắt Face ID
    @IBAction func faceIDSwitchToggled(_ sender: UISwitch) {
        if sender.isOn {
            let context = LAContext()
            var error: NSError?
            
            if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
                context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Xác nhận khuôn mặt để bật đăng nhập nhanh") { success, _ in
                    DispatchQueue.main.async {
                        if success {
                            UserDefaults.standard.set(true, forKey: "isFaceIDEnabled")
                            print("Đã BẬT tính năng Face ID")
                        } else {
                            sender.isOn = false
                        }
                    }
                }
            } else {
                sender.isOn = false
                showAlert(title: "Lỗi", message: "Thiết bị không hỗ trợ Face ID.")
            }
        } else {
            UserDefaults.standard.set(false, forKey: "isFaceIDEnabled")
            print("Đã TẮT tính năng Face ID")
        }
    }

    // MARK: - 3. Mở Menu Chọn Ảnh (Gọi bằng cảm biến chạm)
    @objc private func openAvatarMenu() {
        let alert = UIAlertController(title: "Đổi ảnh đại diện", message: "Chọn ảnh từ:", preferredStyle: .actionSheet)
        
        let cameraAction = UIAlertAction(title: "Camera", style: .default) { _ in
            self.openPicker(source: .camera)
        }
        
        let libraryAction = UIAlertAction(title: "Thư viện ảnh", style: .default) { _ in
            self.openPicker(source: .photoLibrary)
        }
        
        let cancelAction = UIAlertAction(title: "Hủy", style: .cancel, handler: nil)
        
        alert.addAction(cameraAction)
        alert.addAction(libraryAction)
        alert.addAction(cancelAction)
        
        self.present(alert, animated: true)
    }
    
    private func openPicker(source: UIImagePickerController.SourceType) {
        if UIImagePickerController.isSourceTypeAvailable(source) {
            let picker = UIImagePickerController()
            picker.delegate = self
            picker.sourceType = source
            picker.allowsEditing = true // Bật chế độ CROP ảnh vuông
            
            self.present(picker, animated: true)
        } else {
            showAlert(title: "Lỗi", message: "Thiết bị không hỗ trợ nguồn ảnh này.")
        }
    }
    
    // MARK: - 4. Bắt Ảnh Đã Crop Và Tải Lên Server
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: nil)
        
        if let croppedImage = info[.editedImage] as? UIImage {
            self.avatarImageView.image = croppedImage
            
            guard let imageData = croppedImage.jpegData(compressionQuality: 0.8) else { return }
            uploadAvatarToServer(imageData)
        }
    }
    

    // MARK: - Hàm gọi API Alamofire (Đã update chuẩn Swift mới nhất)
    private func uploadAvatarToServer(_ imageData: Data) {
        // ProgressHUD.show("Đang tải ảnh lên...")
        
        let customerId = UserDefaults.standard.string(forKey: "loggedInCustomerId") ?? ""
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.uploadAvatar
        
        AF.upload(multipartFormData: { multipartFormData in
            multipartFormData.append(imageData, withName: "avatar", fileName: "customer_avatar.jpg", mimeType: "image/jpeg")
            
            if let idData = customerId.data(using: .utf8) {
                multipartFormData.append(idData, withName: "customerId")
            }
        }, to: urlString)
        // 👉 ĐỔI SANG responseDecodable Ở ĐÂY:
        .responseDecodable(of: APIResponse<UploadAvatarData>.self) { [weak self] response in
            
            // ProgressHUD.dismiss()
            
            switch response.result {
            case .success(let apiResponse):
                // Nếu server trả về success = true và có kèm data
                if apiResponse.success == true, let data = apiResponse.data {
                    let newAvatarUrl = data.avatarUrl
                    
                    // Lưu link mới vào két sắt
                    UserDefaults.standard.set(newAvatarUrl, forKey: "loggedInCustomerAvatar")
                    self?.showAlert(title: "Thành công", message: "Đã cập nhật ảnh đại diện mới!")
                    
                } else {
                    // Lỗi từ phía server (VD: Không tìm thấy user)
                    self?.showAlert(title: "Thất bại", message: apiResponse.message ?? "Không thể tải ảnh lên hệ thống.")
                    self?.loadUserData()
                }
                
            case .failure(let error):
                // Lỗi mạng, đứt mạng, hoặc sập server
                print("❌ Lỗi upload ảnh: \(error)")
                self?.showAlert(title: "Lỗi mạng", message: "Không thể kết nối đến máy chủ. Vui lòng thử lại sau.")
                self?.loadUserData()
            }
        }
    }

    // MARK: - Tiện ích
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // MARK: - 5. Xử lý Đăng xuất
    // 👉 Nhớ kéo thả Nút Đăng xuất từ Storyboard vào đây nhé!
    @IBAction func logoutButtonTapped(_ sender: UIButton) {
        // Hiện bảng cảnh báo hỏi cho chắc chắn
        let alert = UIAlertController(title: "Đăng xuất", message: "Bạn có chắc chắn muốn thoát tài khoản không?", preferredStyle: .alert)
        
        let confirmAction = UIAlertAction(title: "Đăng xuất", style: .destructive) { _ in
            self.performLogout()
        }
        
        let cancelAction = UIAlertAction(title: "Hủy", style: .cancel, handler: nil)
        
        alert.addAction(confirmAction)
        alert.addAction(cancelAction)
        
        self.present(alert, animated: true, completion: nil)
    }
    
    private func performLogout() {
        // 1. Dọn dẹp Két sắt (Xóa dữ liệu phiên hiện tại)
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "loggedInCustomerId")
        defaults.removeObject(forKey: "loggedInCustomerName")
        defaults.removeObject(forKey: "loggedInCustomerEmail")
        defaults.removeObject(forKey: "loggedInCustomerPhone")
        defaults.removeObject(forKey: "loggedInCustomerAvatar")
        
        // LƯU Ý: Không xóa "savedIdentifier" và "savedPassword" để giữ lại tính năng FaceID cho lần đăng nhập sau.
        // Cũng không xóa "isFaceIDEnabled".
        
        // 2. Chuyển hướng thẳng về màn hình Đăng Nhập
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        // Tìm màn hình SignIn thông qua cái ID vừa đặt ở Bước 1
        if let signInVC = storyboard.instantiateViewController(withIdentifier: "SignInViewController") as? SignInViewController {
            
            // Bọc nó trong một Navigation Controller mới
            let nav = UINavigationController(rootViewController: signInVC)
            nav.modalPresentationStyle = .fullScreen
            
            // Đổi Window Root để khách không thể vuốt ngược lại (Back) vào trong App
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let window = windowScene.windows.first {
                
                // Hiệu ứng chuyển cảnh mờ dần cho sang trọng
                UIView.transition(with: window, duration: 0.4, options: .transitionCrossDissolve, animations: {
                    window.rootViewController = nav
                }, completion: nil)
            }
        }
    }
}
