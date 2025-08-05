import Foundation
import CoreData
import Combine

/// Core Data manager for offline data persistence
class CoreDataManager {
    static let shared = CoreDataManager()
    
    private let modelName = "SocialFeed"
    
    private init() {}
    
    // MARK: - Core Data Stack
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: modelName)
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data store failed to load: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        return container
    }()
    
    var context: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - Save Context
    func saveContext() {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
    
    // MARK: - Feed Operations
    func savePosts(_ posts: [FeedPost]) {
        context.perform {
            for post in posts {
                let postEntity = FeedPostEntity(context: self.context)
                postEntity.id = post.id
                postEntity.timestamp = post.timestamp
                postEntity.contentText = post.content.text
                postEntity.likes = Int32(post.engagementMetrics.likes)
                postEntity.comments = Int32(post.engagementMetrics.comments)
                postEntity.shares = Int32(post.engagementMetrics.shares)
                postEntity.views = Int32(post.engagementMetrics.views)
                
                // Save user
                let userEntity = UserEntity(context: self.context)
                userEntity.id = post.user.id
                userEntity.username = post.user.username
                userEntity.displayName = post.user.displayName
                userEntity.avatarURL = post.user.avatarURL
                userEntity.isVerified = post.user.isVerified
                
                postEntity.user = userEntity
                
                // Save content type and media URLs
                switch post.content {
                case .text:
                    postEntity.contentType = "text"
                case .image(_, let imageURL):
                    postEntity.contentType = "image"
                    postEntity.mediaURL = imageURL
                case .video(_, let thumbnailURL, let videoURL):
                    postEntity.contentType = "video"
                    postEntity.mediaURL = thumbnailURL
                    postEntity.videoURL = videoURL
                }
            }
            
            self.saveContext()
        }
    }
    
    func fetchPosts() -> AnyPublisher<[FeedPost], Never> {
        return Future { promise in
            self.context.perform {
                let request: NSFetchRequest<FeedPostEntity> = FeedPostEntity.fetchRequest()
                request.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
                
                do {
                    let entities = try self.context.fetch(request)
                    let posts = entities.compactMap { entity -> FeedPost? in
                        guard let id = entity.id,
                              let user = entity.user,
                              let username = user.username,
                              let displayName = user.displayName else {
                            return nil
                        }
                        
                        let userModel = User(
                            id: user.id ?? "",
                            username: username,
                            displayName: displayName,
                            avatarURL: user.avatarURL,
                            isVerified: user.isVerified
                        )
                        
                        let engagementMetrics = EngagementMetrics(
                            likes: Int(entity.likes),
                            comments: Int(entity.comments),
                            shares: Int(entity.shares),
                            views: Int(entity.views)
                        )
                        
                        let content: PostContent
                        switch entity.contentType {
                        case "text":
                            content = .text(entity.contentText ?? "")
                        case "image":
                            if let mediaURL = entity.mediaURL {
                                content = .image(text: entity.contentText ?? "", imageURL: mediaURL)
                            } else {
                                content = .text(entity.contentText ?? "")
                            }
                        case "video":
                            if let mediaURL = entity.mediaURL, let videoURL = entity.videoURL {
                                content = .video(text: entity.contentText ?? "", thumbnailURL: mediaURL, videoURL: videoURL)
                            } else {
                                content = .text(entity.contentText ?? "")
                            }
                        default:
                            content = .text(entity.contentText ?? "")
                        }
                        
                        return FeedPost(
                            id: id,
                            user: userModel,
                            content: content,
                            timestamp: entity.timestamp ?? Date(),
                            engagementMetrics: engagementMetrics
                        )
                    }
                    
                    promise(.success(posts))
                } catch {
                    print("Error fetching posts: \(error)")
                    promise(.success([]))
                }
            }
        }
        .eraseToAnyPublisher()
    }
    
    func clearAllPosts() {
        context.perform {
            let request: NSFetchRequest<NSFetchRequestResult> = FeedPostEntity.fetchRequest()
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
            
            do {
                try self.context.execute(deleteRequest)
                self.saveContext()
            } catch {
                print("Error clearing posts: \(error)")
            }
        }
    }
    
    func isOffline() -> Bool {
        // Simple offline detection - in a real app, you'd use Network framework
        return false
    }
} 