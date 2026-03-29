import UIKit
import Alamofire

// ===================================================================
// MARK: - 1. MÀN HÌNH DANH SÁCH LOẠI PHÒNG (MÀN HÌNH CHÍNH)
// ===================================================================
class RoomTypesViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    private var allRoomTypesList: [RoomDiscoveryType] = []
    private var displayRoomTypesList: [RoomDiscoveryType] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupSearchBar()
        fetchAllRoomTypes()
        hideNewKeyboardWhenTappedAround() // Mở comment nếu bạn có dùng extension này
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = .white
    }
    
    private func setupSearchBar() {
        searchBar.delegate = self
        searchBar.backgroundImage = UIImage()
        searchBar.backgroundColor = .white
        searchBar.barTintColor = .black
        
        let textField = searchBar.searchTextField
        textField.backgroundColor = .white
        textField.textColor = .black
        
        if let leftView = textField.leftView as? UIImageView {
            leftView.tintColor = .black
        }
        
        let placeholderText = textField.placeholder ?? "Tìm kiếm..."
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholderText,
            attributes: [.foregroundColor: UIColor.gray]
        )
        
        textField.layer.borderWidth = 1.0
        textField.layer.borderColor = UIColor.black.cgColor
        textField.layer.cornerRadius = 8.0
        textField.clipsToBounds = true
    }

    private func fetchAllRoomTypes() {
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.allRoomTypes
        
        APIClient.shared.request(urlString, method: .get, parameters: nil, encoding: URLEncoding.default)
            .validate()
            // Đã đổi model sang mảng RoomDiscoveryType
            .responseDecodable(of: APIResponse<[RoomDiscoveryType]>.self) { [weak self] response in
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success, let roomList = apiResponse.data {
                        self?.allRoomTypesList = roomList
                        self?.displayRoomTypesList = roomList
                        DispatchQueue.main.async {
                            self?.tableView.reloadData()
                        }
                    } else {
                        self?.showAlert(title: "Thông báo", message: apiResponse.message ?? "Không thể lấy danh sách phòng")
                    }
                case .failure(let error):
                    self?.showAlert(title: "Lỗi kết nối", message: "Đã xảy ra lỗi hệ thống.")
                    print("❌ Lỗi fetchAllRoomTypes: \(error.localizedDescription)")
                }
            }
    }
    
    @IBAction func filterButtonTapped(_ sender: UIButton) {
        searchBar.resignFirstResponder()
        
        if allRoomTypesList.isEmpty {
            showAlert(title: "Thông báo", message: "Chưa có dữ liệu loại phòng để lọc.")
            return
        }
        
        let actionSheet = UIAlertController(title: "Lọc loại phòng", message: "Chọn loại phòng bạn muốn xem", preferredStyle: .actionSheet)
        
        let showAllAction = UIAlertAction(title: "Hiển thị tất cả", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.displayRoomTypesList = self.allRoomTypesList
            self.tableView.reloadData()
        }
        actionSheet.addAction(showAllAction)
        
        for room in allRoomTypesList {
            let roomAction = UIAlertAction(title: room.name, style: .default) { [weak self] _ in
                guard let self = self else { return }
                self.displayRoomTypesList = self.allRoomTypesList.filter { $0.id == room.id }
                self.tableView.reloadData()
            }
            actionSheet.addAction(roomAction)
        }
        
        let cancelAction = UIAlertAction(title: "Hủy", style: .cancel, handler: nil)
        actionSheet.addAction(cancelAction)
        
        if let popoverController = actionSheet.popoverPresentationController {
            popoverController.sourceView = sender
            popoverController.sourceRect = sender.bounds
        }
        
        present(actionSheet, animated: true, completion: nil)
    }
    
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

extension RoomTypesViewController: UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayRoomTypesList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "RoomTypesCell", for: indexPath) as? RoomTypesCell else {
            return UITableViewCell()
        }
        let roomData = displayRoomTypesList[indexPath.row]
        cell.configure(with: roomData)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
    
    // NOTE: Xử lý sự kiện bấm vào Loại Phòng để chuyển sang màn hình Danh Sách Phòng
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedRoomType = displayRoomTypesList[indexPath.row]
        
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let detailVC = storyboard.instantiateViewController(withIdentifier: "DiscoveryRoomDetailViewController") as? DiscoveryRoomDetailViewController {
            
            // Đóng gói và truyền nguyên mảng data sang
            detailVC.roomTypeData = selectedRoomType
            self.navigationController?.pushViewController(detailVC, animated: true)
        }
    }
    
    // Search realtime
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            displayRoomTypesList = allRoomTypesList
        } else {
            displayRoomTypesList = allRoomTypesList.filter { room in
                return room.name.localizedCaseInsensitiveContains(searchText)
            }
        }
        DispatchQueue.main.async {
            self.tableView.reloadData()
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// ===================================================================
// MARK: - 2. MÀN HÌNH DANH SÁCH PHÒNG CHI TIẾT CỦA LOẠI ĐÓ
// ===================================================================
class DiscoveryRoomDetailViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    
    // NOTE: THÊM OUTLET CHO THANH SEARCH -> Nhớ nối dây
    @IBOutlet weak var searchBar: UISearchBar!
    
    var roomTypeData: RoomDiscoveryType?
    
    // Tạo 2 mảng: 1 mảng gốc và 1 mảng để hiển thị (tương tự màn hình loại phòng)
    private var allRoomsList: [RoomDetail] = []
    private var displayRoomsList: [RoomDetail] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        setupTableView()
        setupSearchBar()
        
        // Lấy dữ liệu từ gói data truyền sang
        if let typeData = roomTypeData {
            self.allRoomsList = typeData.rooms
            self.displayRoomsList = typeData.rooms
            self.tableView.reloadData()
        }
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        tableView.backgroundColor = UIColor.white
    }
    
    private func setupSearchBar() {
        searchBar.delegate = self
        searchBar.backgroundImage = UIImage()
        searchBar.backgroundColor = .white
        searchBar.barTintColor = .black
        
        let textField = searchBar.searchTextField
        textField.backgroundColor = .white
        textField.textColor = .black
        
        if let leftView = textField.leftView as? UIImageView {
            leftView.tintColor = .black
        }
        
        let placeholderText = textField.placeholder ?? "Tìm số phòng..."
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholderText,
            attributes: [.foregroundColor: UIColor.gray]
        )
        
        textField.layer.borderWidth = 1.0
        textField.layer.borderColor = UIColor.black.cgColor
        textField.layer.cornerRadius = 8.0
        textField.clipsToBounds = true
    }
    
    // MARK: - Actions (Nút Filter)
    // NOTE: Nối dây nút FILTER của màn hình này vào hàm dưới đây
    @IBAction func filterButtonTapped(_ sender: UIButton) {
        searchBar.resignFirstResponder() // Ẩn bàn phím
        
        if allRoomsList.isEmpty {
            return
        }
        
        // Lọc phòng theo trạng thái sẽ hợp lý hơn là lọc theo tên cho màn hình này
        let actionSheet = UIAlertController(title: "Lọc phòng", message: "Chọn trạng thái phòng bạn muốn xem", preferredStyle: .actionSheet)
        
        // 1. Nút Tất cả
        actionSheet.addAction(UIAlertAction(title: "Tất cả phòng", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.displayRoomsList = self.allRoomsList
            self.tableView.reloadData()
        })
        
        // 2. Nút Phòng Trống
        actionSheet.addAction(UIAlertAction(title: "Phòng Trống", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.displayRoomsList = self.allRoomsList.filter { $0.status.lowercased() == "available" }
            self.tableView.reloadData()
        })
        
        // 3. Nút Đang sử dụng
        actionSheet.addAction(UIAlertAction(title: "Đang sử dụng", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.displayRoomsList = self.allRoomsList.filter { $0.status.lowercased() == "occupied" }
            self.tableView.reloadData()
        })
        
        // 4. Nút Đang bảo trì
        actionSheet.addAction(UIAlertAction(title: "Đang bảo trì", style: .default) { [weak self] _ in
            guard let self = self else { return }
            self.displayRoomsList = self.allRoomsList.filter { $0.status.lowercased() == "maintenance" }
            self.tableView.reloadData()
        })
        
        actionSheet.addAction(UIAlertAction(title: "Hủy", style: .cancel, handler: nil))
        
        if let popoverController = actionSheet.popoverPresentationController {
            popoverController.sourceView = sender
            popoverController.sourceRect = sender.bounds
        }
        
        present(actionSheet, animated: true, completion: nil)
    }
}

// MARK: - TableView & SearchBar Delegate
extension DiscoveryRoomDetailViewController: UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayRoomsList.count // Dùng mảng đã hiển thị/lọc
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "DiscoveryRoomDetailCell", for: indexPath) as? DiscoveryRoomDetailCell else {
            return UITableViewCell()
        }
        let roomData = displayRoomsList[indexPath.row]
        cell.configure(with: roomData)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120 // Chiều cao có thể chỉnh lại nếu có thêm ảnh
    }
    
    // Nơi đây dùng để bắt sự kiện bấm vào từng phòng, đẩy sang Màn Hình Thứ 3 (Nội dung phòng)
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            let selectedRoomDetail = displayRoomsList[indexPath.row]
            
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            if let detailVC = storyboard.instantiateViewController(withIdentifier: "RoomDetailViewController") as? RoomDetailViewController {
                
                detailVC.roomData = selectedRoomDetail
                detailVC.roomTypeName = roomTypeData?.name
                detailVC.hourlyPrice = roomTypeData?.hourlyPrice
                detailVC.dailyPrice = roomTypeData?.dailyPrice
                
                // 🔥 THÊM 3 DÒNG NÀY ĐỂ BỎ CHỮ Ở NÚT BACK CỦA MÀN HÌNH TIẾP THEO
                let backItem = UIBarButtonItem()
                backItem.title = ""
                self.navigationItem.backBarButtonItem = backItem
                
                self.navigationController?.pushViewController(detailVC, animated: true)
            }
        }
    
    // Logic Search theo số phòng
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            displayRoomsList = allRoomsList
        } else {
            displayRoomsList = allRoomsList.filter { room in
                return room.roomNumber.localizedCaseInsensitiveContains(searchText)
            }
        }
        DispatchQueue.main.async {
            self.tableView.reloadData()
        }
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}
