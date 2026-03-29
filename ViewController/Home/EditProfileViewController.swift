import UIKit
import Alamofire

struct UpdateProfileEmptyData: Decodable, Sendable {
    // Bắt buộc phải có cái khiên "nonisolated" này để Alamofire không bị chặn lại
    nonisolated init(from decoder: Decoder) throws {
        // Vì data rỗng nên chúng ta không cần viết code hứng dữ liệu ở trong này
    }
}
class EditProfileViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var usernameEdit: UITextField!
    @IBOutlet weak var passwordEdit: UITextField!
    @IBOutlet weak var fullnameEdit: UITextField!
    @IBOutlet weak var phoneEdit: UITextField!
    @IBOutlet weak var emailEdit: UITextField!
    @IBOutlet weak var saveInfoEdit: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

        self.hideNewKeyboardWhenTappedAround()
        setupUI()
        
        // 👉 1. Vừa mở màn hình lên là lấy dữ liệu cũ điền vào các ô
        loadCurrentData()
    }
    
    private func setupUI() {
        usernameEdit.addNewCustomBorder()
        usernameEdit.setLeftPadding(15)

        passwordEdit.addNewCustomBorder()
        passwordEdit.setLeftPadding(15)
        
        fullnameEdit.addNewCustomBorder()
        fullnameEdit.setLeftPadding(15)
        
        phoneEdit.addNewCustomBorder()
        phoneEdit.setLeftPadding(15)
        
        emailEdit.addNewCustomBorder()
        emailEdit.setLeftPadding(15)
        
        let attributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.black]
        usernameEdit.attributedPlaceholder = NSAttributedString(string: "Tên đăng nhập", attributes: attributes)
        passwordEdit.attributedPlaceholder = NSAttributedString(string: "Mật khẩu", attributes: attributes)
        fullnameEdit.attributedPlaceholder = NSAttributedString(string: "Tên đầy đủ", attributes: attributes)
        phoneEdit.attributedPlaceholder = NSAttributedString(string: "Số điện thoại", attributes: attributes)
        emailEdit.attributedPlaceholder = NSAttributedString(string: "Email", attributes: attributes)
        
        // Bo tròn nút lưu cho đẹp
        saveInfoEdit.layer.cornerRadius = 8
    }
    
    // MARK: - Lấy dữ liệu cũ từ Két sắt
    private func loadCurrentData() {
        fullnameEdit.text = UserDefaults.standard.string(forKey: "loggedInCustomerName")
        phoneEdit.text = UserDefaults.standard.string(forKey: "loggedInCustomerPhone")
        emailEdit.text = UserDefaults.standard.string(forKey: "loggedInCustomerEmail")
        
        // Tài khoản và mật khẩu bạn đã lưu ở màn SignIn để dùng cho FaceID
        usernameEdit.text = UserDefaults.standard.string(forKey: "savedIdentifier")
        passwordEdit.text = UserDefaults.standard.string(forKey: "savedPassword")
    }

    // MARK: - Bắt sự kiện khi bấm nút LƯU
    // 👉 LƯU Ý: Bạn phải kéo thả nút Save trên Storyboard vào hàm này (Action)
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        // Kiểm tra xem khách có bỏ trống ô nào không
        guard let fullName = fullnameEdit.text, !fullName.isEmpty,
              let phone = phoneEdit.text, !phone.isEmpty,
              let email = emailEdit.text, !email.isEmpty,
              let username = usernameEdit.text, !username.isEmpty,
              let password = passwordEdit.text, !password.isEmpty else {
            showAlert(title: "Lỗi", message: "Vui lòng nhập đầy đủ thông tin.")
            return
        }
        
        // Gọi API cập nhật
        updateProfileToServer(fullName: fullName, phone: phone, email: email, username: username, password: password)
    }
    
    // MARK: - Gọi API cập nhật lên Server
    private func updateProfileToServer(fullName: String, phone: String, email: String, username: String, password: String) {
        
        // Lấy ID khách hàng từ két sắt (Bắt buộc phải có để server biết đang sửa ai)
        guard let customerId = UserDefaults.standard.string(forKey: "loggedInCustomerId") else {
            showAlert(title: "Lỗi", message: "Không tìm thấy dữ liệu khách hàng. Vui lòng đăng nhập lại.")
            return
        }
        
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.updateProfile
        
        // Đóng gói dữ liệu gửi đi (Giữ nguyên customerId, sửa các thông tin khác)
        let parameters: [String: Any] = [
            "customerId": customerId,
            "fullName": fullName,
            "phoneNumber": phone,
            "email": email,
            "username": username,
            "password": password
        ]
        
        // Khoá nút lưu để tránh khách bấm nhiều lần
        saveInfoEdit.isEnabled = false
        
        AF.request(urlString, method: .put, parameters: parameters, encoding: JSONEncoding.default)
            .responseDecodable(of: APIResponse<UpdateProfileEmptyData>.self) { [weak self] response in
                
                self?.saveInfoEdit.isEnabled = true
                
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success {
                        
                        // 👉 2. CẬP NHẬT THÀNH CÔNG: Lưu đè dữ liệu mới vào Két sắt
                        UserDefaults.standard.set(fullName, forKey: "loggedInCustomerName")
                        UserDefaults.standard.set(phone, forKey: "loggedInCustomerPhone")
                        UserDefaults.standard.set(email, forKey: "loggedInCustomerEmail")
                        UserDefaults.standard.set(username, forKey: "savedIdentifier")
                        UserDefaults.standard.set(password, forKey: "savedPassword")
                        
                        // Báo thành công và quay lại màn hình trước đó
                        let alert = UIAlertController(title: "Thành công", message: "Đã cập nhật thông tin cá nhân!", preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                            self?.navigationController?.popViewController(animated: true)
                        }))
                        self?.present(alert, animated: true)
                        
                    } else {
                        self?.showAlert(title: "Thất bại", message: apiResponse.message ?? "Không thể cập nhật thông tin.")
                    }
                    
                case .failure(let error):
                    self?.showAlert(title: "Lỗi mạng", message: "Không thể kết nối đến máy chủ. Vui lòng thử lại sau.")
                    print("Lỗi update profile: \(error)")
                }
            }
    }
    
    // MARK: - Tiện ích
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}
