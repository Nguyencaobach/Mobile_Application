import UIKit

// MARK: - EXTENSION CHO UIViewController
// MARK: - EXTENSION CHO UIViewController
extension UIViewController {
    
    /// Gọi hàm này trong viewDidLoad() để ẩn bàn phím khi bấm ra vùng trống
    func hideNewKeyboardWhenTappedAround() {
        // Sửa dismissKeyboard thành dismissNewKeyboard
        let tap = UITapGestureRecognizer(target: self, action: #selector(UIViewController.dismissNewKeyboard))
        tap.cancelsTouchesInView = false
        view.addGestureRecognizer(tap)
    }
    
    @objc func dismissNewKeyboard() {
        view.endEditing(true)
    }
}

// MARK: - EXTENSION CHO UITextField
extension UITextField {
    
    /// Thêm viền và bo góc cho ô nhập liệu
    func addNewCustomBorder(borderColor: UIColor = .black, borderWidth: CGFloat = 1.0, cornerRadius: CGFloat = 8.0) {
        self.layer.borderColor = borderColor.cgColor
        self.layer.borderWidth = borderWidth
        self.layer.cornerRadius = cornerRadius
        self.layer.masksToBounds = true
    }
    
    /// Đẩy lề trái thụt vào một khoảng (ví dụ: 15 pixel) để chữ không dính sát mép
    func setLeftPadding(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }
}

extension UIView {
    
    // 1. Bo góc với độ cong tùy ý (Ví dụ: bo góc nhẹ 8, 10, 16...)
    func roundCorners(radius: CGFloat) {
        self.layer.cornerRadius = radius
        self.clipsToBounds = true
    }
    
    // 2. Bo tròn vo thành hình tròn (Hay dùng cho Avatar)
    func makeCircular() {
        // Lưu ý: Để cái này thành hình tròn hoàn hảo thì Width và Height của ảnh phải bằng nhau (hình vuông)
        self.layer.cornerRadius = self.frame.size.height / 2
        self.clipsToBounds = true
    }
    
    // Hàm mới: Thêm viền màu
    func addBorder(color: UIColor, width: CGFloat) {
        self.layer.borderColor = color.cgColor
        self.layer.borderWidth = width
    }
}

extension UIImageView {
    // Hàm bo tròn ảnh đại diện
    func makeRounded() {
        self.layer.borderWidth = 2.0
        self.layer.borderColor = UIColor.white.cgColor // Viền trắng
        self.contentMode = .scaleAspectFill // Đổ đầy ảnh không bị méo
    }
    
    // Hàm tải ảnh từ link ngầm (Asynchronous)
    func loadImage(from urlString: String, placeholder: UIImage? = nil) {
            self.image = placeholder
            guard let url = URL(string: urlString) else { return }
            
            // BẮT BUỘC PHẢI CÓ DÒNG NÀY ĐỂ KHÔNG BỊ TREO APP
            DispatchQueue.global().async { [weak self] in
                if let data = try? Data(contentsOf: url), let image = UIImage(data: data) {
                    // Tải xong thì cập nhật UI ở luồng chính
                    DispatchQueue.main.async {
                        self?.image = image
                    }
                }
            }
        }
}
