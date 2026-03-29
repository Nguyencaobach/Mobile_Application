import UIKit
import Alamofire

class BookingViewController: UIViewController {
    
    // ==========================================
    // MARK: - Outlets Giao diện Phòng
    // ==========================================
    @IBOutlet weak var roomImageView: UIImageView!
    
    @IBOutlet weak var roomNumberLabel: UILabel!
    @IBOutlet weak var roomTypeLabel: UILabel!
    
    @IBOutlet weak var hourlyPriceLabel: UILabel!
    @IBOutlet weak var dailyPriceLabel: UILabel!
    
    // ==========================================
    // MARK: - Outlets Thông tin khách hàng
    // ==========================================
    @IBOutlet weak var customerNameLabel: UILabel!
    @IBOutlet weak var customerPhoneLabel: UILabel!
    @IBOutlet weak var customerEmailLabel: UILabel!
    
    // ==========================================
    // MARK: - Outlets Nút chọn loại thuê
    // ==========================================
    @IBOutlet weak var hourlyTickButton: UIButton!
    @IBOutlet weak var dailyTickButton: UIButton!
    @IBOutlet weak var ChooseCalender: UIButton!
    @IBOutlet weak var NextButton: UIButton!
    
    @IBOutlet weak var checkInPicker: UIDatePicker!
    @IBOutlet weak var checkOutPicker: UIDatePicker!
    
    
    // ==========================================
    // MARK: - Properties: Hứng dữ liệu truyền sang
    // ==========================================
    var roomData: RoomDetail?
    var roomTypeName: String?
    var hourlyPrice: Double?
    var dailyPrice: Double?
    
    var isRentingHourly: Bool = true
    var chosenDates: [Date] = []
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "Xác nhận đặt phòng"
        
        setupUI()
        loadRoomImage()
        loadCustomerData()
        updateTickButtons()
        
        ChooseCalender.layer.cornerRadius = 10
        ChooseCalender.clipsToBounds = true
        
        NextButton.layer.cornerRadius = 10
        NextButton.clipsToBounds = true
    }
    
    // ==========================================
    // MARK: - Truyền dữ liệu sang màn hình Lịch
    // ==========================================
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "showCalendar" {
            if let calendarVC = segue.destination as? CalendarViewController {
                calendarVC.roomDetailId = self.roomData?.id
            }
        }
    }
    
    // ==========================================
    // MARK: - 1. Hiển thị Thông tin Phòng & Giá
    // ==========================================
    private func setupUI() {
        let rName = roomData?.roomNumber ?? "Chưa rõ"
        let tName = roomTypeName ?? "Chưa rõ"
        
        roomNumberLabel.text = "Phòng \(rName)"
        roomTypeLabel.text = "Loại: \(tName)"
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        
        let hPriceVal = hourlyPrice ?? 0.0
        let dPriceVal = dailyPrice ?? 0.0
        
        let hPriceStr = formatter.string(from: NSNumber(value: hPriceVal)) ?? "0"
        let dPriceStr = formatter.string(from: NSNumber(value: dPriceVal)) ?? "0"
        
        hourlyPriceLabel.text = "Thuê theo giờ: \(hPriceStr) VNĐ"
        dailyPriceLabel.text = "Thuê theo ngày: \(dPriceStr) VNĐ"
        
        if roomImageView != nil {
            roomImageView.layer.cornerRadius = 12
            roomImageView.clipsToBounds = true
            roomImageView.contentMode = .scaleAspectFill
        }
    }
    
    // ==========================================
    // MARK: - 2. Tải Ảnh Phòng (Có Cache mượt mà)
    // ==========================================
    private func loadRoomImage() {
        guard let imageView = roomImageView else { return }
        
        imageView.image = UIImage(systemName: "photo")
        imageView.tintColor = .systemGray4
        
        guard let urlString = roomData?.roomImgUrl, let url = URL(string: urlString) else { return }
        
        if let cachedImage = imageCache.object(forKey: urlString as NSString) {
            imageView.image = cachedImage
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, let image = UIImage(data: data) else { return }
            
            imageCache.setObject(image, forKey: urlString as NSString)
            
            DispatchQueue.main.async {
                self?.roomImageView.image = image
            }
        }.resume()
    }
    
    // ==========================================
    // MARK: - 3. Load Thông tin Khách Hàng
    // ==========================================
    private func loadCustomerData() {
        if let user = UserManager.getUser() {
            customerNameLabel.text = "Người đặt: \(user.fullName)"
            customerPhoneLabel.text = "Số điện thoại: \(user.phoneNumber ?? "Chưa cập nhật")"
            customerEmailLabel.text = "Email: \(user.email ?? "Chưa cập nhật")"
        } else {
            customerNameLabel.text = "Lỗi: Yêu cầu đăng nhập lại"
            customerPhoneLabel.text = "Số điện thoại:"
            customerEmailLabel.text = "Email:"
        }
    }
    
    // ==========================================
    // MARK: - 4. Logic Chọn loại thuê (Tick Button)
    // ==========================================
    @IBAction func hourlyButtonTapped(_ sender: UIButton) {
        isRentingHourly = true
        updateTickButtons()
    }
    
    @IBAction func dailyButtonTapped(_ sender: UIButton) {
        isRentingHourly = false
        updateTickButtons()
    }
    
    private func updateTickButtons() {
        let checkedImage = UIImage(systemName: "checkmark.circle.fill")
        let uncheckedImage = UIImage(systemName: "circle")
        
        if isRentingHourly {
            hourlyTickButton.setImage(checkedImage, for: .normal)
            hourlyTickButton.tintColor = .systemBlue
            
            dailyTickButton.setImage(uncheckedImage, for: .normal)
            dailyTickButton.tintColor = .systemGray
        } else {
            hourlyTickButton.setImage(uncheckedImage, for: .normal)
            hourlyTickButton.tintColor = .systemGray
            
            dailyTickButton.setImage(checkedImage, for: .normal)
            dailyTickButton.tintColor = .systemBlue
        }
    }
    
    // ==========================================
    // MARK: - 5. XÁC NHẬN & GỌI API
    // ==========================================
    @IBAction func confirmBookingTapped(_ sender: UIButton) {
        guard let roomId = roomData?.id else { return }
        let finalCheckIn = checkInPicker.date
        let finalCheckOut = checkOutPicker.date
        
        if finalCheckIn >= finalCheckOut {
            showAlert(title: "Lỗi", message: "Giờ trả phòng phải sau giờ nhận!")
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        // Mở két sắt lấy thông tin
        let savedCustomerId = UserDefaults.standard.string(forKey: "loggedInCustomerId") ?? ""
        let savedFullName = UserDefaults.standard.string(forKey: "loggedInCustomerName") ?? ""
        let savedPhone = UserDefaults.standard.string(forKey: "loggedInCustomerPhone") ?? ""
        let savedEmail = UserDefaults.standard.string(forKey: "loggedInCustomerEmail") ?? ""

        let parameters: [String: Any] = [
            "customer_id": savedCustomerId,
            "guest_name": savedFullName,
            "guest_phone": savedPhone,
            "guest_email": savedEmail,
            "room_detail_id": roomId,
            "expected_checkin": formatter.string(from: finalCheckIn),
            "expected_checkout": formatter.string(from: finalCheckOut),
            "rent_type": isRentingHourly ? "HOURLY" : "DAILY"
        ]
        
        NextButton.isEnabled = false
        NextButton.setTitle("Đang kiểm tra...", for: .normal)
        
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.validateBooking
        
        APIClient.shared.request(urlString, method: .post, parameters: parameters, encoding: JSONEncoding.default)
            .responseDecodable(of: APIResponse<ValidationResponseData>.self) { [weak self] response in
                
                self?.NextButton.isEnabled = true
                self?.NextButton.setTitle("Tiếp tục", for: .normal)
                
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success == true, let validData = apiResponse.data {
                        self?.goToPaymentScreen(validationData: validData)
                    } else {
                        let serverMsg = apiResponse.message ?? "Lỗi dữ liệu từ Server"
                        self?.showAlert(title: "Từ chối", message: serverMsg)
                        print("❌ Lý do từ Server: \(serverMsg)")
                    }
                    
                case .failure(let error):
                    self?.showAlert(title: "Lỗi kết nối", message: "Không thể kết nối tới máy chủ.")
                    print("❌ Lỗi mạng: \(error.localizedDescription)")
                }
            }
    }
    
    // Hàm chuyển sang màn hình Thanh Toán
    private func goToPaymentScreen(validationData: ValidationResponseData) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let paymentVC = storyboard.instantiateViewController(withIdentifier: "PaymentViewController") as? PaymentViewController {
            
            // 1. Dữ liệu phòng
            paymentVC.roomData = self.roomData
            paymentVC.roomTypeName = self.roomTypeName
            paymentVC.isRentingHourly = self.isRentingHourly
            paymentVC.basePrice = isRentingHourly ? (hourlyPrice ?? 0) : (dailyPrice ?? 0)
            
            // 2. Dữ liệu khách
            if let user = UserManager.getUser() {
                paymentVC.customerNameStr = user.fullName
                paymentVC.customerPhoneStr = user.phoneNumber
                paymentVC.customerEmailStr = user.email
            }
            
            // 3. Thời gian
            paymentVC.checkInDate = checkInPicker.date
            paymentVC.checkOutDate = checkOutPicker.date
            
            // 4. Dữ liệu API trả về
            paymentVC.calculatedDuration = validationData.duration
            paymentVC.calculatedTotalAmount = validationData.totalAmount
            paymentVC.qrCodeString = validationData.qrCode
            
            // 👉 CHUYỀN MÃ ORDER SANG THANH TOÁN CHỖ NÀY
            paymentVC.orderCode = validationData.orderCode
            
            self.navigationController?.pushViewController(paymentVC, animated: true)
        }
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
