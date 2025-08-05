import Foundation
import Combine

/// Protocol defining network service capabilities
protocol NetworkServiceProtocol {
    func fetch<T: Decodable>(_ request: URLRequest) -> AnyPublisher<T, NetworkError>
    func fetchData(_ request: URLRequest) -> AnyPublisher<Data, NetworkError>
}

/// Network service implementation using URLSession and Combine
class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(session: URLSession = .shared, decoder: JSONDecoder = JSONDecoder()) {
        self.session = session
        self.decoder = decoder
        
        // Configure decoder for date handling
        self.decoder.dateDecodingStrategy = .iso8601
    }
    
    func fetch<T: Decodable>(_ request: URLRequest) -> AnyPublisher<T, NetworkError> {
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
            .decode(type: T.self, decoder: decoder)
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                }
                return NetworkError.decodingError(error)
            }
            .eraseToAnyPublisher()
    }
    
    func fetchData(_ request: URLRequest) -> AnyPublisher<Data, NetworkError> {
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
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                }
                return NetworkError.networkError(error)
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - Network Errors
enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case decodingError(Error)
    case networkError(Error)
    case noData
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .noData:
            return "No data received"
        }
    }
}

// MARK: - Mock Network Service for Testing
class MockNetworkService: NetworkServiceProtocol {
    private let mockData: [String: Data]
    private let shouldFail: Bool
    private let delay: TimeInterval
    
    init(mockData: [String: Data] = [:], shouldFail: Bool = false, delay: TimeInterval = 0.5) {
        self.mockData = mockData
        self.shouldFail = shouldFail
        self.delay = delay
    }
    
    func fetch<T: Decodable>(_ request: URLRequest) -> AnyPublisher<T, NetworkError> {
        guard let url = request.url?.absoluteString else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        if shouldFail {
            return Fail(error: NetworkError.httpError(500))
                .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        guard let data = mockData[url] else {
            return Fail(error: NetworkError.noData)
                .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        return Just(data)
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { NetworkError.decodingError($0) }
            .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func fetchData(_ request: URLRequest) -> AnyPublisher<Data, NetworkError> {
        guard let url = request.url?.absoluteString else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }
        
        if shouldFail {
            return Fail(error: NetworkError.httpError(500))
                .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        guard let data = mockData[url] else {
            return Fail(error: NetworkError.noData)
                .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        return Just(data)
            .mapError { NetworkError.networkError($0) }
            .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
} 