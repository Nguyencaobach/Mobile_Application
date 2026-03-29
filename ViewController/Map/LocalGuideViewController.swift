import UIKit
import MapKit
import Alamofire

// Lớp Ghim (Annotation) tùy chỉnh để nhét dữ liệu API vào
class LocalGuideAnnotation: MKPointAnnotation {
    var guideData: LocalGuide?
}

class LocalGuideViewController: UIViewController {

    // MARK: - Outlets
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var filterButton: UIButton!
    
    // Các Text (Label) và Nút cố định bên dưới bản đồ
    @IBOutlet weak var locationNameLabel: UILabel!
    @IBOutlet weak var categoryLabel: UILabel!
    @IBOutlet weak var directionButton: UIButton!
    
    // MARK: - Biến lưu trữ dữ liệu
    var allGuides: [LocalGuide] = []
    var selectedGuide: LocalGuide?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupUI()
        setupMap()
        fetchLocalGuides() // Gọi API ngay khi vào màn hình
    }
    
    // MARK: - Setup UI & Map
    private func setupUI() {
        // Giao diện mặc định khi chưa chọn ghim nào
        locationNameLabel.text = "Chạm vào ghim để xem chi tiết"
        categoryLabel.text = ""
        directionButton.isHidden = true // Tạm ẩn nút chỉ đường đi
        
        filterButton.layer.cornerRadius = 8
        directionButton.layer.cornerRadius = 8
    }
    
    private func setupMap() {
        mapView.delegate = self
        // Set tâm bản đồ mặc định (VD: TP.HCM)
        let initialLocation = CLLocationCoordinate2D(latitude: 10.7626, longitude: 106.6601)
        let region = MKCoordinateRegion(center: initialLocation, latitudinalMeters: 5000, longitudinalMeters: 5000)
        mapView.setRegion(region, animated: true)
    }
    
    // MARK: - API Call
    private func fetchLocalGuides() {
        let urlString = APIConfiguration.baseURL + APIConfiguration.Endpoint.localGuides
        
        APIClient.shared.request(urlString, method: .get, parameters: nil, encoding: URLEncoding.default)
            .validate()
            .responseDecodable(of: APIResponse<[LocalGuide]>.self) { [weak self] response in
                
                switch response.result {
                case .success(let apiResponse):
                    if apiResponse.success, let guides = apiResponse.data {
                        self?.allGuides = guides
                        self?.displayGuidesOnMap(guides) // Hiển thị tất cả lên map
                    } else {
                        self?.showAlert(title: "Thông báo", message: apiResponse.message ?? "Không có dữ liệu đề xuất.")
                    }
                    
                case .failure(let error):
                    print("❌ Lỗi lấy danh sách Local Guide: \(error.localizedDescription)")
                    self?.showAlert(title: "Lỗi", message: "Không thể kết nối đến máy chủ.")
                }
            }
    }
    
    // MARK: - Logic Hiển thị Ghim
    private func displayGuidesOnMap(_ guides: [LocalGuide]) {
        // Xóa sạch ghim cũ
        mapView.removeAnnotations(mapView.annotations)
        
        for guide in guides {
            let annotation = LocalGuideAnnotation()
            annotation.coordinate = CLLocationCoordinate2D(latitude: guide.latitude, longitude: guide.longitude)
            annotation.title = guide.name
            annotation.guideData = guide
            
            mapView.addAnnotation(annotation)
        }
    }

    // MARK: - Actions
    
    // Khách bấm nút Lọc trên đỉnh bản đồ
    @IBAction func filterButtonTapped(_ sender: UIButton) {
        let alert = UIAlertController(title: "Lọc Địa Điểm", message: "Chọn danh mục bạn muốn xem", preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "🌟 Xem Tất Cả", style: .default) { _ in
            self.displayGuidesOnMap(self.allGuides)
            self.resetBottomInfo() // Reset chữ ở dưới
        })
        
        let categories = ["RESTAURANT", "CONVENIENCE_STORE", "TRANSPORT", "ATTRACTION"]
        let categoryNames = ["🍽️ Nhà hàng", "🏪 Cửa hàng tiện lợi", "🚌 Trạm xe", "📸 Điểm tham quan"]
        
        for (index, catCode) in categories.enumerated() {
            alert.addAction(UIAlertAction(title: categoryNames[index], style: .default) { _ in
                let filtered = self.allGuides.filter { $0.category == catCode }
                self.displayGuidesOnMap(filtered)
                self.resetBottomInfo() // Lọc xong thì reset chữ ở dưới cho chuẩn
            })
        }
        
        alert.addAction(UIAlertAction(title: "Hủy", style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // Khách bấm nút Chỉ Đường
    @IBAction func directionButtonTapped(_ sender: UIButton) {
        guard let guide = selectedGuide else { return }
        openDirections(latitude: guide.latitude, longitude: guide.longitude, destinationName: guide.name)
    }
    
    // Hàm mở Google Maps / Apple Maps
    private func openDirections(latitude: Double, longitude: Double, destinationName: String) {
        let googleMapsURLString = "comgooglemaps://?saddr=&daddr=\(latitude),\(longitude)&directionsmode=driving"
        
        if let googleMapsURL = URL(string: googleMapsURLString), UIApplication.shared.canOpenURL(googleMapsURL) {
            UIApplication.shared.open(googleMapsURL, options: [:], completionHandler: nil)
        } else {
            let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
            let placemark = MKPlacemark(coordinate: coordinate)
            let mapItem = MKMapItem(placemark: placemark)
            mapItem.name = destinationName
            mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
        }
    }
    
    // MARK: - Helpers
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    // Hàm reset nhanh mấy cái Label bên dưới
    private func resetBottomInfo() {
        self.selectedGuide = nil
        self.locationNameLabel.text = "Chạm vào ghim để xem chi tiết"
        self.categoryLabel.text = ""
        self.directionButton.isHidden = true
    }
}

// MARK: - MKMapViewDelegate
extension LocalGuideViewController: MKMapViewDelegate {
    
    // KHI KHÁCH BẤM VÀO GHIM: Cập nhật chữ và hiện nút Chỉ Đường
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
        if let customAnnotation = view.annotation as? LocalGuideAnnotation,
           let guideData = customAnnotation.guideData {
            
            self.selectedGuide = guideData
            self.locationNameLabel.text = guideData.name
            self.categoryLabel.text = guideData.categoryNameVN
            self.directionButton.isHidden = false
        }
    }
    
    // KHI KHÁCH BẤM CHỖ KHÁC (Bỏ chọn): Trả về mặc định và ẩn nút
    func mapView(_ mapView: MKMapView, didDeselect view: MKAnnotationView) {
        resetBottomInfo()
    }
}
