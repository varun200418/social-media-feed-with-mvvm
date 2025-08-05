import Foundation
import Combine

/// Network service for handling API requests using Combine
class NetworkService {
    static let shared = NetworkService()
    
    private let session: URLSession
    private let baseURL = "https://api.socialfeed.com"
    
    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        config.waitsForConnectivity = true
        self.session = URLSession(configuration: config)
    }
    
    /// Generic method to perform network requests
    /// - Parameter request: The URLRequest to perform
    /// - Returns: A publisher that emits the decoded response or an error
    func perform<T: Decodable>(_ request: URLRequest) -> AnyPublisher<T, NetworkError> {
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }
                
                guard 200...299 ~= httpResponse.statusCode else {
                    throw NetworkError.httpError(httpResponse.statusCode)
                }
                
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                }
                return NetworkError.decodingError(error)
            }
            .eraseToAnyPublisher()
    }
    
    /// Creates a URLRequest for the given endpoint
    /// - Parameters:
    ///   - endpoint: The API endpoint
    ///   - method: The HTTP method
    ///   - parameters: Query parameters
    /// - Returns: Configured URLRequest
    func createRequest(
        endpoint: String,
        method: HTTPMethod = .GET,
        parameters: [String: Any]? = nil
    ) -> URLRequest {
        var components = URLComponents(string: baseURL + endpoint)!
        
        if method == .GET, let parameters = parameters {
            components.queryItems = parameters.map { key, value in
                URLQueryItem(name: key, value: "\(value)")
            }
        }
        
        var request = URLRequest(url: components.url!)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if method != .GET, let parameters = parameters {
            request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        }
        
        return request
    }
}

// MARK: - HTTP Method
enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
}

// MARK: - Network Error
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case noData
    case timeout
    case noConnection
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .httpError(let code):
            return "HTTP error: \(code)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        case .timeout:
            return "Request timeout"
        case .noConnection:
            return "No internet connection"
        }
    }
}

// MARK: - Mock Network Service for Development
class MockNetworkService: NetworkService {
    override func perform<T: Decodable>(_ request: URLRequest) -> AnyPublisher<T, NetworkError> {
        // Simulate network delay
        return Just(())
            .delay(for: .milliseconds(Int.random(in: 500...2000)), scheduler: DispatchQueue.global())
            .tryMap { _ in
                // Simulate occasional network errors
                if Int.random(in: 1...20) == 1 {
                    throw NetworkError.httpError(500)
                }
                
                // Return mock data based on the request
                if T.self == FeedResponse.self {
                    return try JSONDecoder().decode(T.self, from: FeedResponse.mockData)
                }
                
                throw NetworkError.decodingError(NSError(domain: "Mock", code: -1, userInfo: nil))
            }
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                }
                return NetworkError.decodingError(error)
            }
            .eraseToAnyPublisher()
    }
} 