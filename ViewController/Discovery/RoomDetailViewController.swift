import UIKit

let imageCache = NSCache<NSString, UIImage>()
class RoomDetailViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var roomImageView: UIImageView!
    @IBOutlet weak var roomNumberLabel: UILabel!
    @IBOutlet weak var roomTypeLabel: UILabel!
    @IBOutlet weak var capacityLabel: UILabel!
    @IBOutlet weak var floorLabel: UILabel!
    @IBOutlet weak var sizeLabel: UILabel!
    @IBOutlet weak var bedTypeLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    
    @IBOutlet weak var bookingButton: UIButton!
    // 🔥 THÊM 2 OUTLET CHO GIÁ TIỀN (Nhớ nối dây trên Storyboard nhé)
    @IBOutlet weak var hourlyPriceLabel: UILabel!
    @IBOutlet weak var dailyPriceLabel: UILabel!
    
    @IBOutlet weak var amenitiesStackView: UIStackView!

    // MARK: - Biến hứng dữ liệu
    var roomData: RoomDetail?
    var roomTypeName: String?
    // 🔥 THÊM 2 BIẾN ĐỂ HỨNG GIÁ TIỀN TỪ MÀN HÌNH TRƯỚC NÉM SANG
    var hourlyPrice: Double?
    var dailyPrice: Double?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        populateData()
        
        // 1. Xác định độ bo cong (Số càng lớn thì bo càng tròn)
        bookingButton.layer.cornerRadius = 10

        // 2. Bắt buộc: Cắt bỏ các phần góc nhọn bị dư ra ngoài
        bookingButton.clipsToBounds = true
    }
    
    private func setupUI() {
        if roomImageView != nil {
            roomImageView.contentMode = .scaleAspectFill
        }
        
        if amenitiesStackView != nil {
            amenitiesStackView.axis = .vertical
            amenitiesStackView.spacing = 8
            amenitiesStackView.alignment = .leading
        }
    }

    private func populateData() {
        guard let room = roomData else {
            print("❌ LỖI: Không nhận được dữ liệu phòng.")
            return
        }
        
        
        roomNumberLabel.text = "Phòng \(room.roomNumber)"
        roomTypeLabel.text = "Loại phòng: \(roomTypeName ?? "Đang cập nhật")"
        capacityLabel.text = "Sức chứa: \(room.capacity ?? 2) người"
        floorLabel.text = "Vị trí: Tầng \(room.floor ?? 1)"
        sizeLabel.text = "Diện tích: \(room.roomSize ?? 0) m2"
        bedTypeLabel.text = "Loại giường: \(room.bedType ?? "Đang cập nhật")"
        
        // ==========================================
        // 🔥 ĐỊNH DẠNG VÀ HIỂN THỊ GIÁ TIỀN
        // ==========================================
        let currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .decimal
        currencyFormatter.groupingSeparator = ","
        currencyFormatter.maximumFractionDigits = 0
        
        if let hPrice = hourlyPrice, let formattedHPrice = currencyFormatter.string(from: NSNumber(value: hPrice)) {
            hourlyPriceLabel.text = "Giá giờ: \(formattedHPrice) VNĐ"
        } else {
            hourlyPriceLabel.text = "Giá giờ: Đang cập nhật"
        }
        
        if let dPrice = dailyPrice, let formattedDPrice = currencyFormatter.string(from: NSNumber(value: dPrice)) {
            dailyPriceLabel.text = "Giá ngày: \(formattedDPrice) VNĐ"
        } else {
            dailyPriceLabel.text = "Giá ngày: Đang cập nhật"
        }
        
        // ==========================================
        // TRẠNG THÁI PHÒNG
        // ==========================================
        switch room.status.lowercased() {
        case "available":
            statusLabel.text = "Trạng thái: Trống"
            statusLabel.textColor = .systemGreen
        case "occupied":
            statusLabel.text = "Trạng thái: Đang sử dụng"
            statusLabel.textColor = .systemRed
        case "maintenance":
            statusLabel.text = "Trạng thái: Đang bảo trì"
            statusLabel.textColor = .systemOrange
        default:
            statusLabel.text = "Trạng thái: \(room.status)"
            statusLabel.textColor = .black
        }
        
        setupAmenities(room.amenities)
        loadImage(from: room.roomImgUrl)
    }
    
    // MARK: - Logic xử lý giao diện Tiện ích (3 cột)
    private func setupAmenities(_ amenities: [String]?) {
        // Xóa hết rác cũ trong StackView
        amenitiesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        // Tăng khoảng cách giữa CÁC HÀNG cho thoáng (không bị dính trên dưới)
        amenitiesStackView.spacing = 16
        
        guard let amenities = amenities, !amenities.isEmpty else {
            let emptyLabel = UILabel()
            emptyLabel.text = "Không có thông tin tiện ích"
            emptyLabel.textColor = .gray
            emptyLabel.font = UIFont.systemFont(ofSize: 18)
            amenitiesStackView.addArrangedSubview(emptyLabel)
            return
        }
        
        // Cấu hình: 3 tiện ích 1 hàng
        let itemsPerRow = 3
        
        // Vòng lặp cắt mảng thành từng đoạn nhỏ (mỗi đoạn 3 phần tử)
        for i in stride(from: 0, to: amenities.count, by: itemsPerRow) {
            let end = min(i + itemsPerRow, amenities.count)
            let chunk = Array(amenities[i..<end])
            
            // Tạo một StackView ngang cho 1 HÀNG
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fillEqually // Ép 3 cột chia đều không gian
            rowStack.alignment = .top            // Căn lề trên cùng để icon luôn thẳng hàng
            rowStack.spacing = 12                // Khoảng cách giữa CÁC CỘT (không bị dính trái phải)
            
            // Tạo nhãn cho từng tiện ích trong hàng
            for amenity in chunk {
                let label = createAmenityLabel(text: amenity)
                rowStack.addArrangedSubview(label)
            }
            
            // Nhét thêm "Ô trống tàng hình" nếu hàng cuối bị thiếu món
            if chunk.count < itemsPerRow {
                let emptySpacesNeeded = itemsPerRow - chunk.count
                for _ in 0..<emptySpacesNeeded {
                    let emptyView = UIView()
                    rowStack.addArrangedSubview(emptyView)
                }
            }
            
            // Nhét hàng ngang vào StackView dọc khổng lồ của màn hình
            amenitiesStackView.addArrangedSubview(rowStack)
        }
    }
    
    // Hàm phụ trợ: Sinh ra một cái Label chứa Icon và Text cỡ 18
    private func createAmenityLabel(text: String) -> UILabel {
        let label = UILabel()
        
        // Icon dấu check xanh
        let iconAttachment = NSTextAttachment()
        iconAttachment.image = UIImage(systemName: "checkmark.circle.fill")?.withTintColor(.systemGreen)
        // Phóng to icon lên chút (18x18) cho tương xứng với cỡ chữ 18
        iconAttachment.bounds = CGRect(x: 0, y: -3, width: 18, height: 18)
        
        let attributedString = NSMutableAttributedString(attachment: iconAttachment)
        attributedString.append(NSAttributedString(string: " \(text)"))
        
        label.attributedText = attributedString
        label.font = UIFont.systemFont(ofSize: 18) // Cỡ chữ to 18 theo yêu cầu
        label.textColor = .black
        label.numberOfLines = 0 // Cho phép tự động rớt dòng nếu chữ quá dài, không bị chèn ép
        
        return label
    }
    
    // MARK: - Logic Load Ảnh
    private func loadImage(from urlString: String?) {
        roomImageView.image = UIImage(systemName: "photo")
        roomImageView.tintColor = .systemGray4
        
        guard let urlString = urlString, let url = URL(string: urlString) else { return }
        
        if let cachedImage = imageCache.object(forKey: urlString as NSString) {
            self.roomImageView.image = cachedImage
            return
        }
        
        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, let image = UIImage(data: data) else { return }
            imageCache.setObject(image, forKey: urlString as NSString)
            DispatchQueue.main.async { self?.roomImageView.image = image }
        }.resume()
    }
    
    // ==========================================
    // MARK: - Actions (Nút bấm dưới cùng)
    // ==========================================
    
    // Nút Đặt Ngay
    @IBAction func bookNowTapped(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        
        // Khởi tạo màn hình Đặt phòng
        if let bookingVC = storyboard.instantiateViewController(withIdentifier: "BookingViewController") as? BookingViewController {
            
            // Truyền 4 dữ liệu bạn đã có sẵn sang màn hình Booking
            bookingVC.roomData = self.roomData
            bookingVC.roomTypeName = self.roomTypeName
            bookingVC.hourlyPrice = self.hourlyPrice
            bookingVC.dailyPrice = self.dailyPrice
            
            let backItem = UIBarButtonItem()
            backItem.title = "Quay lại"
            self.navigationItem.backBarButtonItem = backItem
            
            // Chuyển sang màn hình Đặt phòng
            self.navigationController?.pushViewController(bookingVC, animated: true)
        }
    }
    
    // Nút Thêm vào giỏ hàng
    @IBAction func addToCartTapped(_ sender: UIButton) {
        print("🚀 Đã bấm Thêm vào giỏ hàng - Logic gọi API sẽ viết sau")
        
        let alert = UIAlertController(title: "Thành công", message: "Đã thêm phòng vào giỏ hàng", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}
