import UIKit

class ScrollBannerViewController: UIViewController, UIScrollViewDelegate {

    // 1. Kéo Outlet từ Storyboard vào đây
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var pageControl: UIPageControl!
    
    let images = ["banner1", "banner2", "banner3", "banner4"]
    var timer: Timer?
    var currentIndex = 0

    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.delegate = self
        
        //scrollView.roundCorners(radius: 10)
        //scrollView.addBorder(color: .white, width: 1.5)
        setupPageControl()
        startTimer()
    }
    
    // Hàm viewDidLayoutSubviews chạy sau khi giao diện đã chia tỷ lệ xong
    // Setup ảnh ở đây để lấy được chiều rộng (width) chuẩn nhất
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        setupScrollViewImages()
    }

    func setupPageControl() {
        pageControl.numberOfPages = images.count
        pageControl.currentPage = 0
    }
    
    func setupScrollViewImages() {
        scrollView.subviews.forEach { $0.removeFromSuperview() }
        
        let scrollWidth = scrollView.frame.width
        let scrollHeight = scrollView.frame.height
        
        scrollView.contentSize = CGSize(width: scrollWidth * CGFloat(images.count), height: scrollHeight)
        
        for i in 0..<images.count {
            // Kiểm tra xem có lấy được ảnh không
            guard let img = UIImage(named: images[i]) else { continue }
            
            // 1. Tính toán kích thước thực của ảnh để cái Khung có thể ôm sát khít
            let imageRatio = img.size.width / img.size.height
            let scrollRatio = scrollWidth / scrollHeight
            
            var realWidth: CGFloat = 0
            var realHeight: CGFloat = 0
            
            if imageRatio > scrollRatio {
                // Ảnh dẹt hơn khung -> Bám sát 2 mép trái phải, mép trên dưới bị dư
                realWidth = scrollWidth
                realHeight = scrollWidth / imageRatio
            } else {
                // Ảnh cao hơn khung -> Bám sát mép trên dưới, 2 mép trái phải bị dư
                realHeight = scrollHeight
                realWidth = scrollHeight * imageRatio
            }
            
            // 2. Tính toán toạ độ x, y để căn giữa bức ảnh vào giữa trang cuộn
            let xOffset = (scrollWidth * CGFloat(i)) + ((scrollWidth - realWidth) / 2)
            let yOffset = (scrollHeight - realHeight) / 2
            
            // 3. Tạo ImageView với cái Khung đã được tính toán ôm sát khít bức ảnh
            let imageView = UIImageView(frame: CGRect(x: xOffset, y: yOffset, width: realWidth, height: realHeight))
            imageView.image = img
            imageView.contentMode = .scaleAspectFill // Khung đã chuẩn tỷ lệ rồi nên dùng Fill ảnh vẫn không bị cắt
            imageView.clipsToBounds = true
            
            // 4. Gọi 2 hàm của bạn ở đây. Lúc này viền sẽ ôm chặt mép ảnh và bo góc hoàn hảo!
            imageView.roundCorners(radius: 10)
            imageView.addBorder(color: .white, width: 1.5)
            
            scrollView.addSubview(imageView)
        }
    }
    
    // MARK: - Timer Logic tự động lướt
    func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(timeInterval: 4.0, target: self, selector: #selector(autoScroll), userInfo: nil, repeats: true)
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    @objc func autoScroll() {
        currentIndex += 1
        
        // Nếu tới ảnh cuối thì quay về 0
        if currentIndex >= images.count {
            currentIndex = 0
        }
        
        // Tính toạ độ X mới và bắt Scroll View cuộn tới đó
        let xOffset = CGFloat(currentIndex) * scrollView.frame.width
        scrollView.setContentOffset(CGPoint(x: xOffset, y: 0), animated: true)
        
        pageControl.currentPage = currentIndex
    }
    
    // MARK: - Xử lý thao tác lướt tay của người dùng
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        stopTimer() // Chạm tay vào thì dừng tự động
    }
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        // Tính lại xem người dùng vừa lướt tới bức ảnh số mấy
        let page = Int(scrollView.contentOffset.x / scrollView.frame.width)
        currentIndex = page
        pageControl.currentPage = currentIndex
        
        startTimer() // Thả tay ra thì đếm giờ chạy tự động tiếp
    }
}
