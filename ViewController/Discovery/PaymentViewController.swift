import UIKit
import Alamofire

class PaymentViewController: UIViewController {
    
    // ==========================================
    // MARK: - Outlets Giao diện (Từ Storyboard của bạn)
    // ==========================================
    @IBOutlet weak var RoomTypes: UILabel!
    @IBOutlet weak var RoomName: UILabel!
    @IBOutlet weak var CustomerName: UILabel!
    @IBOutlet weak var PhoneNumber: UILabel!
    @IBOutlet weak var Email: UILabel!
    @IBOutlet weak var TypeOfRental: UILabel!
    @IBOutlet weak var RentCost: UILabel!
    @IBOutlet weak var DayCheckIn: UILabel!
    @IBOutlet weak var DayCheckOut: UILabel!
    @IBOutlet weak var Total: UILabel!
    @IBOutlet weak var QrCode: UIImageView!
    
    // ==========================================
    // MARK: - Biến hứng dữ liệu từ màn Booking
    // ==========================================
    var roomData: RoomDetail?
    var roomTypeName: String?
    
    var customerNameStr: String?
    var customerPhoneStr: String?
    var customerEmailStr: String?
    
    var isRentingHourly: Bool = true
    var basePrice: Double = 0.0
    
    var checkInDate: Date?
    var checkOutDate: Date?
    
    var calculatedDuration: Int = 0
    var calculatedTotalAmount: Double = 0.0
    var qrCodeString: String? // Chuỗi chứa dữ liệu mã QR từ Server
    var orderCode: Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Thanh toán"
        
        setupUI()
        generateQRCodeImage()
    }
    
    // ==========================================
    // MARK: - Hiển thị dữ liệu lên màn hình
    // ==========================================
    private func setupUI() {
        // 1. Thông tin phòng
        RoomTypes.text = roomTypeName ?? "Chưa rõ"
        RoomName.text = roomData?.roomNumber ?? "Chưa rõ"
        
        // 2. Thông tin khách hàng
        CustomerName.text = customerNameStr ?? "Chưa rõ"
        PhoneNumber.text = customerPhoneStr ?? "Chưa rõ"
        Email.text = customerEmailStr ?? "Chưa rõ"
        
        // 3. Hình thức và Giá thuê
        let numFormatter = NumberFormatter()
        numFormatter.numberStyle = .decimal
        let priceStr = numFormatter.string(from: NSNumber(value: basePrice)) ?? "0"
        
        if isRentingHourly {
            TypeOfRental.text = "Thuê theo giờ"
            RentCost.text = "\(priceStr) đ / Giờ"
        } else {
            TypeOfRental.text = "Thuê theo ngày"
            RentCost.text = "\(priceStr) đ / Ngày"
        }
        
        // 4. Ngày giờ nhận/trả
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm dd/MM/yyyy"
        
        if let inDate = checkInDate {
            DayCheckIn.text = dateFormatter.string(from: inDate)
        }
        
        if let outDate = checkOutDate {
            DayCheckOut.text = dateFormatter.string(from: outDate)
        }
        
        // 5. Tổng tiền cần thanh toán
        let totalStr = numFormatter.string(from: NSNumber(value: calculatedTotalAmount)) ?? "0"
        Total.text = "Tổng tiền phòng: \(totalStr) VNĐ"
        
        // Làm đẹp khung chứa mã QR
        if QrCode != nil {
            QrCode.layer.cornerRadius = 10
            QrCode.layer.borderWidth = 1
            QrCode.layer.borderColor = UIColor.lightGray.cgColor
            QrCode.clipsToBounds = true
        }
    }
    
    // ==========================================
    // MARK: - Hàm vẽ mã QR PayOS
    // ==========================================
    private func generateQRCodeImage() {
        guard let qrString = qrCodeString else { return }
        let data = qrString.data(using: .ascii)
        
        if let filter = CIFilter(name: "CIQRCodeGenerator") {
            filter.setValue(data, forKey: "inputMessage")
            // Phóng to mã QR để nó không bị mờ
            let transform = CGAffineTransform(scaleX: 10, y: 10)
            
            if let output = filter.outputImage?.transformed(by: transform) {
                QrCode.image = UIImage(ciImage: output)
            }
        }
    }
    
    @IBAction func confirmPaymentTapped(_ sender: UIButton) {
        // Hiện thông báo đang kiểm tra
        sender.setTitle("Đang kiểm tra...", for: .normal)
        sender.isEnabled = false
        
        checkPaymentStatus(orderCode: self.orderCode, button: sender)
    }
    
    private func checkPaymentStatus(orderCode: Int, button: UIButton) {
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.checkPaymentStatus
        let parameters: [String: Any] = ["orderCode": orderCode]
        
        APIClient.shared.request(urlString, method: .post, parameters: parameters, encoding: JSONEncoding.default)
            .validate()
            .responseDecodable(of: APIResponse<String>.self) { [weak self] response in
                
                DispatchQueue.main.async {
                    button.setTitle("Xác nhận đã thanh toán", for: .normal)
                    button.isEnabled = true
                }
                
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success {
                        // 🟢 THANH TOÁN THÀNH CÔNG -> Đã nhận được tiền
                        self?.showSuccessAlertAndGoHome(message: "Thanh toán thành công! Phòng của bạn đã được giữ.")
                    } else {
                        // 🔴 CHƯA NHẬN ĐƯỢC TIỀN
                        self?.showAlert(title: "Chờ chút", message: "Hệ thống chưa ghi nhận giao dịch. Nếu bạn vừa chuyển khoản, vui lòng đợi 1-2 phút rồi bấm kiểm tra lại nhé!")
                    }
                case .failure(let error):
                    print("Lỗi call API check payment:", error)
                    self?.showAlert(title: "Lỗi", message: "Không thể kết nối đến máy chủ.")
                }
            }
    }
    
    // Hàm hiển thị Alert Thành công và quay về Home
    private func showSuccessAlertAndGoHome(message: String) {
        let alert = UIAlertController(title: "Tuyệt vời 🎉", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Về trang chủ", style: .default, handler: { _ in
            self.navigationController?.popToRootViewController(animated: true)
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    // Hàm hiển thị Alert Lỗi thông thường
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Đã hiểu", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
    
}
