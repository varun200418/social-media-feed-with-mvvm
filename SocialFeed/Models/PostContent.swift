import Foundation

/// Represents different types of post content
enum PostContent: Codable, Equatable {
    case text(String)
    case image(text: String, imageURL: URL)
    case video(text: String, thumbnailURL: URL, videoURL: URL)
    
    /// Returns the text content regardless of the content type
    var text: String {
        switch self {
        case .text(let text):
            return text
        case .image(let text, _):
            return text
        case .video(let text, _, _):
            return text
        }
    }
    
    /// Returns true if the content includes media
    var hasMedia: Bool {
        switch self {
        case .text:
            return false
        case .image, .video:
            return true
        }
    }
    
    /// Returns the media URL if available
    var mediaURL: URL? {
        switch self {
        case .text:
            return nil
        case .image(_, let imageURL):
            return imageURL
        case .video(_, let thumbnailURL, _):
            return thumbnailURL
        }
    }
    
    /// Returns the video URL if this is a video post
    var videoURL: URL? {
        switch self {
        case .video(_, _, let videoURL):
            return videoURL
        case .text, .image:
            return nil
        }
    }
}

// MARK: - Coding Keys
extension PostContent {
    private enum CodingKeys: String, CodingKey {
        case type
        case text
        case imageURL
        case thumbnailURL
        case videoURL
    }
    
    private enum ContentType: String, Codable {
        case text
        case image
        case video
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(ContentType.self, forKey: .type)
        let text = try container.decode(String.self, forKey: .text)
        
        switch type {
        case .text:
            self = .text(text)
        case .image:
            let imageURL = try container.decode(URL.self, forKey: .imageURL)
            self = .image(text: text, imageURL: imageURL)
        case .video:
            let thumbnailURL = try container.decode(URL.self, forKey: .thumbnailURL)
            let videoURL = try container.decode(URL.self, forKey: .videoURL)
            self = .video(text: text, thumbnailURL: thumbnailURL, videoURL: videoURL)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case .text(let text):
            try container.encode(ContentType.text, forKey: .type)
            try container.encode(text, forKey: .text)
        case .image(let text, let imageURL):
            try container.encode(ContentType.image, forKey: .type)
            try container.encode(text, forKey: .text)
            try container.encode(imageURL, forKey: .imageURL)
        case .video(let text, let thumbnailURL, let videoURL):
            try container.encode(ContentType.video, forKey: .type)
            try container.encode(text, forKey: .text)
            try container.encode(thumbnailURL, forKey: .thumbnailURL)
            try container.encode(videoURL, forKey: .videoURL)
        }
    }
} 