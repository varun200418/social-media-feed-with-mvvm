import Foundation
import Combine

/// View state for the feed
enum FeedViewState {
    case idle
    case loading
    case loaded([FeedPost])
    case error(Error)
    case refreshing
}

/// ViewModel for the social media feed
class FeedViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published private(set) var state: FeedViewState = .idle
    @Published private(set) var posts: [FeedPost] = []
    @Published private(set) var isLoading = false
    @Published private(set) var isRefreshing = false
    @Published private(set) var hasMoreContent = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var isOffline = false
    
    // MARK: - Private Properties
    private let feedService: FeedServiceProtocol
    private let coreDataManager: CoreDataManager
    private var cancellables = Set<AnyCancellable>()
    private var nextCursor: String?
    private var lastRefreshDate: Date?
    
    // MARK: - Initialization
    init(feedService: FeedServiceProtocol = MockFeedService(), coreDataManager: CoreDataManager = CoreDataManager.shared) {
        self.feedService = feedService
        self.coreDataManager = coreDataManager
        
        setupBindings()
        loadInitialData()
    }
    
    // MARK: - Public Methods
    func loadFeed() {
        guard !isLoading else { return }
        
        state = .loading
        isLoading = true
        errorMessage = nil
        
        feedService.fetchFeed(cursor: nextCursor)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    self?.handleFeedResponse(response)
                }
            )
            .store(in: &cancellables)
    }
    
    func refreshFeed() {
        guard !isRefreshing else { return }
        
        state = .refreshing
        isRefreshing = true
        errorMessage = nil
        
        feedService.refreshFeed(since: lastRefreshDate)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isRefreshing = false
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    self?.handleRefreshResponse(response)
                }
            )
            .store(in: &cancellables)
    }
    
    func loadMoreContent() {
        guard hasMoreContent && !isLoading else { return }
        loadFeed()
    }
    
    func retry() {
        errorMessage = nil
        loadFeed()
    }
    
    // MARK: - Private Methods
    private func setupBindings() {
        // Monitor offline status
        Timer.publish(every: 5.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.isOffline = self?.coreDataManager.isOffline() ?? false
            }
            .store(in: &cancellables)
    }
    
    private func loadInitialData() {
        // Try to load from cache first
        coreDataManager.fetchPosts()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] cachedPosts in
                if !cachedPosts.isEmpty {
                    self?.posts = cachedPosts
                    self?.state = .loaded(cachedPosts)
                }
                // Always try to load fresh data
                self?.loadFeed()
            }
            .store(in: &cancellables)
    }
    
    private func handleFeedResponse(_ response: FeedResponse) {
        let newPosts = response.posts
        
        if nextCursor == nil {
            // Initial load
            posts = newPosts
            state = .loaded(newPosts)
        } else {
            // Pagination
            posts.append(contentsOf: newPosts)
            state = .loaded(posts)
        }
        
        nextCursor = response.pagination.nextCursor
        hasMoreContent = response.pagination.hasMore
        
        // Cache the posts
        coreDataManager.savePosts(newPosts)
    }
    
    private func handleRefreshResponse(_ response: FeedResponse) {
        let newPosts = response.posts
        
        // Insert new posts at the beginning
        posts.insert(contentsOf: newPosts, at: 0)
        state = .loaded(posts)
        
        lastRefreshDate = Date()
        
        // Cache the new posts
        coreDataManager.savePosts(newPosts)
    }
    
    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription
        state = .error(error)
        
        // If we have cached data, don't show error state
        if !posts.isEmpty {
            state = .loaded(posts)
        }
    }
}

// MARK: - Feed Item ViewModel
class FeedItemViewModel: ObservableObject {
    @Published private(set) var post: FeedPost
    @Published private(set) var isImageLoaded = false
    @Published private(set) var imageData: Data?
    
    init(post: FeedPost) {
        self.post = post
        loadImageIfNeeded()
    }
    
    private func loadImageIfNeeded() {
        guard let imageURL = post.content.mediaURL else { return }
        
        URLSession.shared.dataTaskPublisher(for: imageURL)
            .map(\.data)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { _ in },
                receiveValue: { [weak self] data in
                    self?.imageData = data
                    self?.isImageLoaded = true
                }
            )
            .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
} 