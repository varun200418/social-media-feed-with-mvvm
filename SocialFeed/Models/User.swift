import Foundation

/// Represents a user in the social media feed
struct User: Identifiable, Codable, Equatable {
    let id: String
    let username: String
    let displayName: String
    let avatarURL: URL?
    let isVerified: Bool
    
    init(id: String, username: String, displayName: String, avatarURL: URL? = nil, isVerified: Bool = false) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.isVerified = isVerified
    }
}

// MARK: - Mock Data
extension User {
    static let mockUsers: [User] = [
        User(id: "1", username: "john_doe", displayName: "John Doe", avatarURL: URL(string: "https://picsum.photos/100/100?random=1"), isVerified: true),
        User(id: "2", username: "jane_smith", displayName: "Jane Smith", avatarURL: URL(string: "https://picsum.photos/100/100?random=2"), isVerified: false),
        User(id: "3", username: "tech_guru", displayName: "Tech Guru", avatarURL: URL(string: "https://picsum.photos/100/100?random=3"), isVerified: true),
        User(id: "4", username: "design_master", displayName: "Design Master", avatarURL: URL(string: "https://picsum.photos/100/100?random=4"), isVerified: false),
        User(id: "5", username: "code_ninja", displayName: "Code Ninja", avatarURL: URL(string: "https://picsum.photos/100/100?random=5"), isVerified: true)
    ]
} 