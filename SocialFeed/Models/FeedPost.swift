import Foundation

/// Represents engagement metrics for a post
struct EngagementMetrics: Codable, Equatable {
    let likes: Int
    let comments: Int
    let shares: Int
    let views: Int
    
    init(likes: Int = 0, comments: Int = 0, shares: Int = 0, views: Int = 0) {
        self.likes = likes
        self.comments = comments
        self.shares = shares
        self.views = views
    }
}

/// Represents a post in the social media feed
struct FeedPost: Identifiable, Codable, Equatable {
    let id: String
    let user: User
    let content: PostContent
    let timestamp: Date
    let engagementMetrics: EngagementMetrics
    
    init(id: String, user: User, content: PostContent, timestamp: Date = Date(), engagementMetrics: EngagementMetrics = EngagementMetrics()) {
        self.id = id
        self.user = user
        self.content = content
        self.timestamp = timestamp
        self.engagementMetrics = engagementMetrics
    }
    
    /// Returns a formatted timestamp string
    var formattedTimestamp: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
    
    /// Returns true if the post has media content
    var hasMedia: Bool {
        content.hasMedia
    }
}

// MARK: - Mock Data
extension FeedPost {
    static let mockPosts: [FeedPost] = [
        FeedPost(
            id: "1",
            user: User.mockUsers[0],
            content: .text("Just finished building an amazing iOS app with MVVM and Combine! The architecture is so clean and the reactive programming makes everything flow beautifully. #iOS #Swift #MVVM #Combine"),
            timestamp: Date().addingTimeInterval(-3600),
            engagementMetrics: EngagementMetrics(likes: 42, comments: 8, shares: 3, views: 156)
        ),
        FeedPost(
            id: "2",
            user: User.mockUsers[1],
            content: .image(
                text: "Beautiful sunset from my balcony tonight! 🌅",
                imageURL: URL(string: "https://picsum.photos/400/300?random=1")!
            ),
            timestamp: Date().addingTimeInterval(-7200),
            engagementMetrics: EngagementMetrics(likes: 89, comments: 12, shares: 7, views: 342)
        ),
        FeedPost(
            id: "3",
            user: User.mockUsers[2],
            content: .text("The key to writing maintainable code is not just following patterns, but understanding why they exist. MVVM isn't just about separation of concerns - it's about making your code testable, readable, and scalable."),
            timestamp: Date().addingTimeInterval(-10800),
            engagementMetrics: EngagementMetrics(likes: 156, comments: 23, shares: 15, views: 789)
        ),
        FeedPost(
            id: "4",
            user: User.mockUsers[3],
            content: .video(
                text: "Check out this amazing design process! 🎨",
                thumbnailURL: URL(string: "https://picsum.photos/400/300?random=2")!,
                videoURL: URL(string: "https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_1mb.mp4")!
            ),
            timestamp: Date().addingTimeInterval(-14400),
            engagementMetrics: EngagementMetrics(likes: 234, comments: 45, shares: 28, views: 1247)
        ),
        FeedPost(
            id: "5",
            user: User.mockUsers[4],
            content: .text("Debugging tip: When working with Combine, always use the .print() operator to see what's happening in your publisher chain. It's like having X-ray vision for your data flow! 🔍"),
            timestamp: Date().addingTimeInterval(-18000),
            engagementMetrics: EngagementMetrics(likes: 67, comments: 9, shares: 4, views: 298)
        ),
        FeedPost(
            id: "6",
            user: User.mockUsers[0],
            content: .image(
                text: "Coffee and code - the perfect combination ☕️💻",
                imageURL: URL(string: "https://picsum.photos/400/300?random=3")!
            ),
            timestamp: Date().addingTimeInterval(-21600),
            engagementMetrics: EngagementMetrics(likes: 123, comments: 18, shares: 11, views: 567)
        ),
        FeedPost(
            id: "7",
            user: User.mockUsers[1],
            content: .text("Just learned about Core Data's new async/await support in iOS 15. This is a game-changer for data persistence! The integration with Combine is seamless."),
            timestamp: Date().addingTimeInterval(-25200),
            engagementMetrics: EngagementMetrics(likes: 89, comments: 14, shares: 6, views: 423)
        ),
        FeedPost(
            id: "8",
            user: User.mockUsers[2],
            content: .video(
                text: "Live coding session: Building a social media feed with MVVM",
                thumbnailURL: URL(string: "https://picsum.photos/400/300?random=4")!,
                videoURL: URL(string: "https://sample-videos.com/zip/10/mp4/SampleVideo_1280x720_2mb.mp4")!
            ),
            timestamp: Date().addingTimeInterval(-28800),
            engagementMetrics: EngagementMetrics(likes: 445, comments: 67, shares: 89, views: 2341)
        )
    ]
} 