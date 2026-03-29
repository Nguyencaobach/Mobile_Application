import Foundation
import Alamofire

class APIClient {
    // Session dùng chung (Bạn giữ nguyên đoạn code cũ)
    static let shared: Session = {
        let configuration = URLSessionConfiguration.default
        configuration.httpAdditionalHeaders = [
            "ngrok-skip-browser-warning": "true",
            "Content-Type": "application/json"
        ]
        return Session(configuration: configuration)
    }()
}

