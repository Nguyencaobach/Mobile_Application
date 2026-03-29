import UIKit

// MARK: - 1. Cell hiển thị Loại Phòng
class RoomTypesCell: UITableViewCell {
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var hourlyPriceLabel: UILabel!
    @IBOutlet weak var dailyPriceLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        self.backgroundColor = .clear
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true
        contentView.layer.borderWidth = 1.0
        contentView.layer.borderColor = UIColor.black.cgColor
        self.selectionStyle = .none
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let margins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        contentView.frame = contentView.frame.inset(by: margins)
    }

    func configure(with model: RoomDiscoveryType) {
        nameLabel.text = "Loại phòng: \(model.name)"
        
        let currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .decimal
        currencyFormatter.groupingSeparator = ","
        currencyFormatter.maximumFractionDigits = 0
        
        if let formattedHPrice = currencyFormatter.string(from: NSNumber(value: model.hourlyPrice)) {
            hourlyPriceLabel.text = "Giá giờ: \(formattedHPrice) VNĐ"
        }
        if let formattedDPrice = currencyFormatter.string(from: NSNumber(value: model.dailyPrice)) {
            dailyPriceLabel.text = "Giá ngày: \(formattedDPrice) VNĐ"
        }
    }
}

// MARK: - 2. Cell hiển thị Danh Sách Phòng Chi Tiết
class DiscoveryRoomDetailCell: UITableViewCell {
    
    @IBOutlet weak var roomNumberLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    
    // NOTE: THÊM OUTLET CHO ẢNH PHÒNG -> Nhớ nối dây trên Storyboard
    @IBOutlet weak var roomImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        setupUI()
    }

    private func setupUI() {
        self.backgroundColor = .clear
        contentView.backgroundColor = .white
        contentView.layer.cornerRadius = 12
        contentView.layer.masksToBounds = true
        contentView.layer.borderWidth = 1.0
        contentView.layer.borderColor = UIColor.black.cgColor
        self.selectionStyle = .none
        
        // Bo góc cho cái ảnh luôn cho đẹp (nếu bạn đã nối dây)
        if roomImageView != nil {
            roomImageView.layer.cornerRadius = 8
            roomImageView.clipsToBounds = true
            roomImageView.contentMode = .scaleAspectFill
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let margins = UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
        contentView.frame = contentView.frame.inset(by: margins)
    }

    func configure(with model: RoomDetail) {
        roomNumberLabel.text = "Số phòng: \(model.roomNumber)"
        
        // Xử lý trạng thái phòng
        switch model.status.lowercased() {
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
            statusLabel.text = "Trạng thái: \(model.status)"
            statusLabel.textColor = .black
        }
        
        // NOTE: XỬ LÝ LOAD ẢNH TỪ URL
        // Đặt ảnh mặc định trong lúc chờ tải
        if roomImageView != nil {
            roomImageView.image = UIImage(systemName: "photo")
            roomImageView.tintColor = .lightGray
            
            if let urlString = model.roomImgUrl, let url = URL(string: urlString) {
                // Tải ảnh dưới nền để không bị lag app khi cuộn
                URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
                    if let data = data, let image = UIImage(data: data) {
                        DispatchQueue.main.async {
                            self?.roomImageView.image = image
                        }
                    }
                }.resume()
            }
        }
    }
}
