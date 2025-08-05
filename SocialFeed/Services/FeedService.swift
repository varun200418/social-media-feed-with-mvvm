import Foundation
import Combine

/// Response wrapper for feed API
struct FeedResponse: Codable {
    let posts: [FeedPost]
    let pagination: PaginationInfo
    
    static let mockData: Data = {
        let response = FeedResponse(
            posts: FeedPost.mockPosts,
            pagination: PaginationInfo(hasMore: true, nextCursor: "next_page_cursor")
        )
        return try! JSONEncoder().encode(response)
    }()
}

/// Pagination information
struct PaginationInfo: Codable {
    let hasMore: Bool
    let nextCursor: String?
}

/// Protocol for feed data operations
protocol FeedServiceProtocol {
    func fetchFeed(cursor: String?) -> AnyPublisher<FeedResponse, NetworkError>
    func refreshFeed(since: Date?) -> AnyPublisher<FeedResponse, NetworkError>
}

/// Service for handling feed operations
class FeedService: FeedServiceProtocol {
    private let networkService: NetworkService
    
    init(networkService: NetworkService = NetworkService.shared) {
        self.networkService = networkService
    }
    
    func fetchFeed(cursor: String?) -> AnyPublisher<FeedResponse, NetworkError> {
        var parameters: [String: Any] = ["limit": 20]
        if let cursor = cursor {
            parameters["cursor"] = cursor
        }
        
        let request = networkService.createRequest(
            endpoint: "/api/v1/feed",
            method: .GET,
            parameters: parameters
        )
        
        return networkService.perform(request)
    }
    
    func refreshFeed(since: Date?) -> AnyPublisher<FeedResponse, NetworkError> {
        var parameters: [String: Any] = [:]
        if let since = since {
            let formatter = ISO8601DateFormatter()
            parameters["since"] = formatter.string(from: since)
        }
        
        let request = networkService.createRequest(
            endpoint: "/api/v1/feed/latest",
            method: .GET,
            parameters: parameters
        )
        
        return networkService.perform(request)
    }
}

/// Mock implementation for development and testing
class MockFeedService: FeedServiceProtocol {
    func fetchFeed(cursor: String?) -> AnyPublisher<FeedResponse, NetworkError> {
        return Just(FeedResponse(
            posts: FeedPost.mockPosts,
            pagination: PaginationInfo(hasMore: true, nextCursor: "mock_cursor")
        ))
        .delay(for: .milliseconds(Int.random(in: 500...1500)), scheduler: DispatchQueue.global())
        .setFailureType(to: NetworkError.self)
        .eraseToAnyPublisher()
    }
    
    func refreshFeed(since: Date?) -> AnyPublisher<FeedResponse, NetworkError> {
        return Just(FeedResponse(
            posts: Array(FeedPost.mockPosts.prefix(3)),
            pagination: PaginationInfo(hasMore: false, nextCursor: nil)
        ))
        .delay(for: .milliseconds(Int.random(in: 300...800)), scheduler: DispatchQueue.global())
        .setFailureType(to: NetworkError.self)
        .eraseToAnyPublisher()
    }
} 