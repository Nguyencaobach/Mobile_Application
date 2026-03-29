import UIKit
import FSCalendar
import Alamofire // Hoặc thư viện bạn đang dùng cho APIClient

class CalendarViewController: UIViewController {

    // Nhận ID từ màn hình Booking truyền sang
    var roomDetailId: String?
    
    // Mảng chứa toàn bộ dữ liệu từ API
    var lockedIntervals: [LockedInterval] = []
    
    // Mảng chứa lịch của riêng ngày đang được chọn (để đổ ra TableView)
    var selectedDateBookings: [LockedInterval] = []

    // Kéo từ Storyboard vào
    @IBOutlet weak var calendar: FSCalendar!
    @IBOutlet weak var tableView: UITableView!

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Lịch Đã Đặt"
        
        setupViews()
        fetchLockedDatesFromAPI()
    }
    
    private func setupViews() {
        calendar.delegate = self
        calendar.dataSource = self
        
        tableView.delegate = self
        tableView.dataSource = self
        
        // =====================================
        // 🔥 TUỲ CHỈNH MÀU SẮC LỊCH
        // =====================================
        // 1. Nền lịch màu trắng
        calendar.backgroundColor = .white
        
        // 2. Chữ của các ngày màu đen
        calendar.appearance.titleDefaultColor = .black
        
        // 3. Chữ của Tháng/Năm ở trên cùng màu đen
        calendar.appearance.headerTitleColor = .black
        
        // 4. Chữ của các ngày trong tuần (T2, T3...) màu đen
        calendar.appearance.weekdayTextColor = .black
        
        // 5. Đặt nền của TableView màu trắng luôn cho đồng bộ
        tableView.backgroundColor = .white
        // =====================================
        
        // Chọn sẵn ngày hôm nay khi mở màn hình
        calendar.select(Date())
    }
    
    // ==========================================
    // MARK: - GỌI API THEO CHUẨN MỚI
    // ==========================================
    private func fetchLockedDatesFromAPI() {
        guard let roomId = roomDetailId else { return }
        
        // 🔥 Đã sửa lại chỗ ghép URL sử dụng APIConfiguration của bạn
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.lockedDates
        
        // Đưa tham số vào Parameters (Alamofire sẽ tự động chuyển thành ?room_detail_id=...)
        let parameters: [String: Any] = [
            "room_detail_id": roomId
        ]
        
        // Gọi API sử dụng hàm mẫu
        APIClient.shared.request(urlString, method: .get, parameters: parameters, encoding: URLEncoding.default)
            .validate()
            .responseDecodable(of: APIResponse<[LockedInterval]>.self) { [weak self] response in
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success == true, let intervals = apiResponse.data {
                        // 1. Lưu dữ liệu
                        self?.lockedIntervals = intervals
                        
                        // 2. Cập nhật giao diện trên Main Thread
                        DispatchQueue.main.async {
                            self?.calendar.reloadData()
                            
                            // Lọc dữ liệu TableView cho ngày hiện tại
                            if let today = self?.calendar.selectedDate {
                                self?.updateBookingsList(for: today)
                            }
                        }
                    } else {
                        self?.showAlert(title: "Thông báo", message: apiResponse.message ?? "Không thể tải lịch phòng.")
                    }
                    
                case .failure(let error):
                    self?.showAlert(title: "Lỗi kết nối", message: "Đã xảy ra lỗi hệ thống.")
                    print("❌ Lỗi fetchLockedDatesFromAPI: \(error.localizedDescription)")
                }
            }
    }
    
    // ==========================================
    // MARK: - LOGIC LỌC DỮ LIỆU CHO TABLEVIEW
    // ==========================================
    private func updateBookingsList(for date: Date) {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        guard let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay) else { return }
        
        // Lọc ra các booking có thời gian cắt ngang ngày đang chọn
        selectedDateBookings = lockedIntervals.filter { interval in
            guard let checkIn = interval.checkInDate, let checkOut = interval.checkOutDate else { return false }
            return checkIn < endOfDay && checkOut > startOfDay
        }
        
        tableView.reloadData()
    }
    
    // Hàm hiển thị thông báo dùng chung
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

// ==========================================
// MARK: - CẤU HÌNH FSCALENDAR (Hiển thị chấm đỏ)
// ==========================================
extension CalendarViewController: FSCalendarDelegate, FSCalendarDataSource, FSCalendarDelegateAppearance {
    
    // Tính toán số sự kiện (chấm) dưới mỗi ngày
    func calendar(_ calendar: FSCalendar, numberOfEventsFor date: Date) -> Int {
        let cal = Calendar.current
        let startOfDay = cal.startOfDay(for: date)
        guard let endOfDay = cal.date(byAdding: .day, value: 1, to: startOfDay) else { return 0 }
        
        // Nếu ngày đó có bất kỳ booking nào vắt ngang qua, trả về 1 (hiện 1 chấm)
        let hasBooking = lockedIntervals.contains { interval in
            guard let checkIn = interval.checkInDate, let checkOut = interval.checkOutDate else { return false }
            return checkIn < endOfDay && checkOut > startOfDay
        }
        
        return hasBooking ? 1 : 0
    }
    
    // Đổi màu chấm sự kiện thành màu Đỏ
    func calendar(_ calendar: FSCalendar, appearance: FSCalendarAppearance, eventDefaultColorsFor date: Date) -> [UIColor]? {
        return [.systemRed]
    }
    
    // Khi bấm vào 1 ngày trên lịch -> Cập nhật TableView bên dưới
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        updateBookingsList(for: date)
    }
}

// ==========================================
// MARK: - CẤU HÌNH TABLEVIEW (Hiển thị giờ chi tiết)
// ==========================================
extension CalendarViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // Nếu không có booking, hiển thị 1 cell thông báo trống
        return selectedDateBookings.isEmpty ? 1 : selectedDateBookings.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "BookingCell")
        
        // =====================================
        // 1. CHỈNH NỀN CELL THÀNH MÀU TRẮNG
        // =====================================
        cell.backgroundColor = .white3
        cell.contentView.backgroundColor = .white3 // Thêm dòng này để chắc chắn trắng 100% trên iOS mới
        
        if selectedDateBookings.isEmpty {
            cell.textLabel?.text = "Ngày này trống hoàn toàn"
            cell.textLabel?.textColor = .systemGreen
            
            cell.detailTextLabel?.text = "Phòng sẵn sàng để đón khách"
            
            // 2. CHỮ BÊN TRONG CELL MÀU ĐEN
            cell.detailTextLabel?.textColor = .black
            
            return cell
        }
        
        let booking = selectedDateBookings[indexPath.row]
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm dd/MM/yyyy"
        
        if let checkIn = booking.checkInDate, let checkOut = booking.checkOutDate {
            
            // Tiêu đề vẫn giữ màu Đỏ cảnh báo như cũ
            cell.textLabel?.text = "Đã có lịch đặt trước"
            cell.textLabel?.textColor = .systemRed
            
            // Khung giờ hiển thị
            cell.detailTextLabel?.text = "Nhận lúc: \(formatter.string(from: checkIn)) \nTrả lúc: \(formatter.string(from: checkOut))"
            cell.detailTextLabel?.numberOfLines = 2
            
            // =====================================
            // 3. CHỮ "NHẬN LÚC / TRẢ LÚC" THÀNH MÀU ĐEN
            // =====================================
            cell.detailTextLabel?.textColor = .black
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
}
