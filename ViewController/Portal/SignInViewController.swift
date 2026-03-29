import UIKit
import Alamofire
import LocalAuthentication // BẮT BUỘC IMPORT ĐỂ DÙNG FACE ID

class SignInViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var identifierTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var loginButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
        passwordTextField.isSecureTextEntry = true
        
        self.hideNewKeyboardWhenTappedAround()
        
        identifierTextField.addNewCustomBorder()
        identifierTextField.setLeftPadding(15)

        passwordTextField.addNewCustomBorder()
        passwordTextField.setLeftPadding(15)
        
        let attributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.black]
        identifierTextField.attributedPlaceholder = NSAttributedString(string: "Tên đăng nhập", attributes: attributes)
        passwordTextField.attributedPlaceholder = NSAttributedString(string: "Mật khẩu", attributes: attributes)
        
        // KIỂM TRA: Nếu khách đã gạt công tắc Bật Face ID trong Profile
        // let isFaceIDEnabled = UserDefaults.standard.bool(forKey: "isFaceIDEnabled")
        /*
        if isFaceIDEnabled {
            // Tự động kích hoạt quét mặt luôn khi vừa mở màn hình đăng nhập
            triggerFaceIDLogin()
        }
         */
    }
    
    @IBAction func faceIconButtonTapped(_ sender: UIButton) {
        let isEnabled = UserDefaults.standard.bool(forKey: "isFaceIDEnabled")
        if isEnabled {
            triggerFaceIDLogin()
        } else {
            showAlert(title: "Thông báo", message: "Bạn chưa thiết lập Face ID trong Profile.")
        }
    }
    
    // MARK: - Actions
    // Nút đăng nhập thủ công
    @IBAction func loginButtonTapped(_ sender: UIButton) {
        guard let identifier = identifierTextField.text, !identifier.isEmpty,
              let password = passwordTextField.text, !password.isEmpty else {
            showAlert(title: "Lỗi", message: "Vui lòng nhập đầy đủ tài khoản và mật khẩu")
            return
        }
        
        // Gọi API kiểm tra
        performLogin(identifier: identifier, password: password)
    }
    
    // MARK: - Face ID Logic
    private func triggerFaceIDLogin() {
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Đăng nhập nhanh vào Khách Sạn") { [weak self] success, _ in
                DispatchQueue.main.async {
                    if success {
                        // QUÉT MẶT THÀNH CÔNG: Lấy thông tin tài khoản đã lưu từ Két sắt ra
                        let savedIdentifier = UserDefaults.standard.string(forKey: "savedIdentifier") ?? ""
                        let savedPassword = UserDefaults.standard.string(forKey: "savedPassword") ?? ""
                        
                        if !savedIdentifier.isEmpty && !savedPassword.isEmpty {
                            // Gọi lại hàm Đăng nhập bằng API y hệt lúc nhập tay
                            self?.performLogin(identifier: savedIdentifier, password: savedPassword)
                        } else {
                            self?.showAlert(title: "Lỗi", message: "Dữ liệu đăng nhập bị mất. Vui lòng đăng nhập bằng tay 1 lần để hệ thống ghi nhớ.")
                        }
                    } else {
                        // Quét xịt hoặc bấm huỷ: Cho họ gõ tay, không làm gì cả
                    }
                }
            }
        }
    }
    // Logic Face ID là Nếu khuôn mặt đã hợp lệ ững dụng sẽ tự động tìm Username và password đẫ được lưu trong UserDefault rồi truyền cho hàm performLogin
    
    // MARK: - API Logic
    private func performLogin(identifier: String, password: String) {
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.login
        let parameters: [String: Any] = ["identifier": identifier, "password": password]
        
        loginButton.isEnabled = false // Khoá nút bấm tránh bấm 2 lần
        
        APIClient.shared.request(urlString, method: .post, parameters: parameters, encoding: JSONEncoding.default)
                    .validate()
                    .responseDecodable(of: APIResponse<CustomerData>.self) { [weak self] response in // Backend trả về kết quả thành công hệ thống dùng JSONDecoder để đổ cữ liệu vào model CustomerData
                        
                        DispatchQueue.main.async {
                            self?.loginButton.isEnabled = true
                        }
                
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success, let customerInfo = apiResponse.data {
                        
                        // 1. ĐĂNG NHẬP THÀNH CÔNG -> Lưu đè lại mọi thông tin mới nhất vào két
                        UserManager.saveUser(customerInfo)
                        
                        // Lưu các dữ liệu để phục vụ thanh toán
                        UserDefaults.standard.set(customerInfo.customerId, forKey: "loggedInCustomerId")
                        UserDefaults.standard.set(customerInfo.fullName, forKey: "loggedInCustomerName")
                        UserDefaults.standard.set(customerInfo.phoneNumber, forKey: "loggedInCustomerPhone")
                        UserDefaults.standard.set(customerInfo.email, forKey: "loggedInCustomerEmail")
                        UserDefaults.standard.set(customerInfo.avatarUrl, forKey: "loggedInCustomerAvatar")
                        
                        // 👉 LƯU TÀI KHOẢN VÀ MẬT KHẨU ĐỂ LẦN SAU DÙNG FACE ID
                        UserDefaults.standard.set(identifier, forKey: "savedIdentifier")
                        UserDefaults.standard.set(password, forKey: "savedPassword")
                        // ------------------------------------
                        
                        self?.performSegue(withIdentifier: "goToHome", sender: customerInfo)
                    } else {
                        self?.showAlert(title: "Thất bại", message: apiResponse.message ?? "Sai thông tin đăng nhập")
                    }
                    
                case .failure(let error):
                    var errorMessage = "Lỗi kết nối hoặc hệ thống đang bận."
                    if let data = response.data,
                       let errorResponse = try? JSONDecoder().decode(APIResponse<CustomerData>.self, from: data),
                       let backendMessage = errorResponse.message {
                        errorMessage = backendMessage
                    }
                    
                    self?.showAlert(title: "Đăng nhập thất bại", message: errorMessage)
                    print("❌ Lỗi: \(error.localizedDescription)")
                }
            }
    }
    
    // MARK: - Navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
    }
    
    // MARK: - Helper Methods
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}
