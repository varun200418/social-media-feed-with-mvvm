import XCTest
import Combine
@testable import SocialFeed

final class FeedViewModelTests: XCTestCase {
    var viewModel: FeedViewModel!
    var mockFeedService: MockFeedService!
    var cancellables: Set<AnyCancellable>!
    
    override func setUp() {
        super.setUp()
        mockFeedService = MockFeedService()
        viewModel = FeedViewModel(feedService: mockFeedService)
        cancellables = Set<AnyCancellable>()
    }
    
    override func tearDown() {
        viewModel = nil
        mockFeedService = nil
        cancellables = nil
        super.tearDown()
    }
    
    // MARK: - Initial State Tests
    
    func testInitialState() {
        XCTAssertEqual(viewModel.state, .idle)
        XCTAssertTrue(viewModel.posts.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.isRefreshing)
        XCTAssertTrue(viewModel.hasMoreContent)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isOffline)
    }
    
    // MARK: - Load Feed Tests
    
    func testLoadFeedSuccess() {
        // Given
        let expectation = XCTestExpectation(description: "Feed loaded successfully")
        let mockPosts = FeedPost.mockPosts
        
        // When
        viewModel.$posts
            .dropFirst() // Skip initial empty state
            .sink { posts in
                XCTAssertEqual(posts.count, mockPosts.count)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadFeed()
        
        // Then
        wait(for: [expectation], timeout: 2.0)
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    func testLoadFeedFailure() {
        // Given
        let expectation = XCTestExpectation(description: "Feed load failed")
        mockFeedService.shouldFail = true
        
        // When
        viewModel.$errorMessage
            .dropFirst() // Skip initial nil state
            .sink { errorMessage in
                XCTAssertNotNil(errorMessage)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadFeed()
        
        // Then
        wait(for: [expectation], timeout: 2.0)
        XCTAssertEqual(viewModel.state, .error)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertTrue(viewModel.posts.isEmpty)
    }
    
    func testLoadFeedLoadingState() {
        // Given
        let expectation = XCTestExpectation(description: "Loading state observed")
        
        // When
        viewModel.$isLoading
            .dropFirst() // Skip initial false state
            .sink { isLoading in
                XCTAssertTrue(isLoading)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.loadFeed()
        
        // Then
        wait(for: [expectation], timeout: 2.0)
    }
    
    // MARK: - Refresh Feed Tests
    
    func testRefreshFeedSuccess() {
        // Given
        let expectation = XCTestExpectation(description: "Feed refreshed successfully")
        
        // When
        viewModel.$isRefreshing
            .dropFirst() // Skip initial false state
            .sink { isRefreshing in
                XCTAssertFalse(isRefreshing) // Should be false after refresh completes
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.refreshFeed()
        
        // Then
        wait(for: [expectation], timeout: 2.0)
        XCTAssertEqual(viewModel.state, .loaded)
    }
    
    func testRefreshFeedFailure() {
        // Given
        let expectation = XCTestExpectation(description: "Feed refresh failed")
        mockFeedService.shouldFail = true
        
        // When
        viewModel.$errorMessage
            .dropFirst() // Skip initial nil state
            .sink { errorMessage in
                XCTAssertNotNil(errorMessage)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        viewModel.refreshFeed()
        
        // Then
        wait(for: [expectation], timeout: 2.0)
        XCTAssertEqual(viewModel.state, .error)
    }
    
    // MARK: - Load More Content Tests
    
    func testLoadMoreContentSuccess() {
        // Given
        let expectation = XCTestExpectation(description: "More content loaded")
        
        // First load initial feed
        viewModel.loadFeed()
        
        // Wait for initial load to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // When
            self.viewModel.$posts
                .dropFirst() // Skip current posts
                .sink { posts in
                    XCTAssertGreaterThan(posts.count, FeedPost.mockPosts.count)
                    expectation.fulfill()
                }
                .store(in: &self.cancellables)
            
            self.viewModel.loadMoreContent()
        }
        
        // Then
        wait(for: [expectation], timeout: 3.0)
    }
    
    func testLoadMoreContentNoMoreContent() {
        // Given
        let expectation = XCTestExpectation(description: "No more content available")
        mockFeedService.hasMoreContent = false
        
        // First load initial feed
        viewModel.loadFeed()
        
        // Wait for initial load to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // When
            self.viewModel.$hasMoreContent
                .dropFirst() // Skip initial true state
                .sink { hasMore in
                    XCTAssertFalse(hasMore)
                    expectation.fulfill()
                }
                .store(in: &self.cancellables)
            
            self.viewModel.loadMoreContent()
        }
        
        // Then
        wait(for: [expectation], timeout: 3.0)
    }
    
    // MARK: - Retry Tests
    
    func testRetryAfterError() {
        // Given
        let expectation = XCTestExpectation(description: "Retry successful")
        mockFeedService.shouldFail = true
        
        // First attempt fails
        viewModel.loadFeed()
        
        // Wait for failure
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Reset to success
            self.mockFeedService.shouldFail = false
            
            // When retrying
            self.viewModel.$state
                .dropFirst() // Skip current error state
                .sink { state in
                    if state == .loaded {
                        expectation.fulfill()
                    }
                }
                .store(in: &self.cancellables)
            
            self.viewModel.retry()
        }
        
        // Then
        wait(for: [expectation], timeout: 3.0)
        XCTAssertEqual(viewModel.state, .loaded)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    // MARK: - Offline State Tests
    
    func testOfflineState() {
        // Given
        let expectation = XCTestExpectation(description: "Offline state detected")
        
        // When
        viewModel.$isOffline
            .dropFirst() // Skip initial false state
            .sink { isOffline in
                XCTAssertTrue(isOffline)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        
        // Simulate offline state
        viewModel.checkOfflineStatus()
        
        // Then
        wait(for: [expectation], timeout: 1.0)
    }
    
    // MARK: - Feed Item ViewModel Tests
    
    func testFeedItemViewModel() {
        // Given
        let post = FeedPost.mockPosts[0]
        let itemViewModel = FeedItemViewModel(post: post)
        
        // Then
        XCTAssertEqual(itemViewModel.post.id, post.id)
        XCTAssertEqual(itemViewModel.post.user.username, post.user.username)
        XCTAssertEqual(itemViewModel.post.content.text, post.content.text)
    }
    
    // MARK: - Performance Tests
    
    func testLoadFeedPerformance() {
        measure {
            let expectation = XCTestExpectation(description: "Performance test")
            
            viewModel.$state
                .dropFirst()
                .sink { state in
                    if state == .loaded {
                        expectation.fulfill()
                    }
                }
                .store(in: &cancellables)
            
            viewModel.loadFeed()
            wait(for: [expectation], timeout: 5.0)
        }
    }
}

// MARK: - Mock Feed Service for Testing
class MockFeedService: FeedServiceProtocol {
    var shouldFail = false
    var hasMoreContent = true
    private var callCount = 0
    
    func fetchFeed(cursor: String?, limit: Int) -> AnyPublisher<FeedResponse, Error> {
        callCount += 1
        
        if shouldFail {
            return Fail(error: NSError(domain: "MockError", code: 500, userInfo: nil))
                .delay(for: .seconds(0.5), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        let posts = FeedPost.mockPosts
        let response = FeedResponse(
            posts: posts,
            pagination: PaginationInfo(
                nextCursor: hasMoreContent ? "next_cursor_\(callCount)" : nil,
                hasMore: hasMoreContent
            )
        )
        
        return Just(response)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func refreshFeed(since: Date?) -> AnyPublisher<FeedResponse, Error> {
        return fetchFeed(cursor: nil, limit: 20)
    }
} 