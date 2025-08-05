import UIKit
import Combine

/// Protocol for custom feed item plugins
protocol FeedPluginProtocol {
    /// Unique identifier for the plugin
    var pluginId: String { get }
    
    /// Display name for the plugin
    var displayName: String { get }
    
    /// Version of the plugin
    var version: String { get }
    
    /// Whether the plugin can handle the given post
    func canHandle(_ post: FeedPost) -> Bool
    
    /// Create a cell for the given post
    func createCell(for post: FeedPost, in tableView: UITableView, at indexPath: IndexPath) -> UITableViewCell
    
    /// Configure the cell with the given post
    func configureCell(_ cell: UITableViewCell, with post: FeedPost, viewModel: FeedItemViewModel)
    
    /// Get the height for the cell
    func cellHeight(for post: FeedPost, in tableView: UITableView) -> CGFloat
}

/// Plugin manager for handling custom feed items
class FeedPluginManager: ObservableObject {
    @Published private(set) var plugins: [FeedPluginProtocol] = []
    
    static let shared = FeedPluginManager()
    
    private init() {}
    
    /// Register a new plugin
    func registerPlugin(_ plugin: FeedPluginProtocol) {
        // Check if plugin with same ID already exists
        if plugins.contains(where: { $0.pluginId == plugin.pluginId }) {
            print("Warning: Plugin with ID \(plugin.pluginId) already registered")
            return
        }
        
        plugins.append(plugin)
        objectWillChange.send()
    }
    
    /// Unregister a plugin
    func unregisterPlugin(withId pluginId: String) {
        plugins.removeAll { $0.pluginId == pluginId }
        objectWillChange.send()
    }
    
    /// Get all plugins that can handle the given post
    func pluginsForPost(_ post: FeedPost) -> [FeedPluginProtocol] {
        return plugins.filter { $0.canHandle(post) }
    }
    
    /// Get the first plugin that can handle the given post
    func firstPluginForPost(_ post: FeedPost) -> FeedPluginProtocol? {
        return plugins.first { $0.canHandle(post) }
    }
    
    /// Clear all plugins
    func clearAllPlugins() {
        plugins.removeAll()
        objectWillChange.send()
    }
}

// MARK: - Example Plugin Implementation
class AdvertisementPlugin: FeedPluginProtocol {
    let pluginId = "com.socialfeed.plugin.advertisement"
    let displayName = "Advertisement Plugin"
    let version = "1.0.0"
    
    func canHandle(_ post: FeedPost) -> Bool {
        // This plugin handles posts with specific advertisement markers
        return post.content.text.contains("#ad") || post.content.text.contains("#sponsored")
    }
    
    func createCell(for post: FeedPost, in tableView: UITableView, at indexPath: IndexPath) -> UITableViewCell {
        let cell = AdvertisementCell(style: .default, reuseIdentifier: AdvertisementCell.reuseIdentifier)
        return cell
    }
    
    func configureCell(_ cell: UITableViewCell, with post: FeedPost, viewModel: FeedItemViewModel) {
        guard let adCell = cell as? AdvertisementCell else { return }
        adCell.configure(with: post, viewModel: viewModel)
    }
    
    func cellHeight(for post: FeedPost, in tableView: UITableView) -> CGFloat {
        return 120.0 // Fixed height for advertisement cells
    }
}

/// Example advertisement cell
class AdvertisementCell: UITableViewCell {
    static let reuseIdentifier = "AdvertisementCell"
    
    private let adLabel = UILabel()
    private let contentLabel = UILabel()
    private let sponsoredBadge = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .systemYellow.withAlphaComponent(0.1)
        
        adLabel.text = "ADVERTISEMENT"
        adLabel.font = .systemFont(ofSize: 12, weight: .bold)
        adLabel.textColor = .systemOrange
        
        sponsoredBadge.text = "SPONSORED"
        sponsoredBadge.font = .systemFont(ofSize: 10, weight: .medium)
        sponsoredBadge.textColor = .systemGray
        sponsoredBadge.backgroundColor = .systemGray5
        sponsoredBadge.textAlignment = .center
        sponsoredBadge.layer.cornerRadius = 4
        sponsoredBadge.layer.masksToBounds = true
        
        contentLabel.font = .systemFont(ofSize: 14, weight: .regular)
        contentLabel.textColor = .label
        contentLabel.numberOfLines = 0
        
        [adLabel, contentLabel, sponsoredBadge].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            adLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            adLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            
            sponsoredBadge.centerYAnchor.constraint(equalTo: adLabel.centerYAnchor),
            sponsoredBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            sponsoredBadge.widthAnchor.constraint(equalToConstant: 80),
            sponsoredBadge.heightAnchor.constraint(equalToConstant: 20),
            
            contentLabel.topAnchor.constraint(equalTo: adLabel.bottomAnchor, constant: 8),
            contentLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    
    func configure(with post: FeedPost, viewModel: FeedItemViewModel) {
        contentLabel.text = post.content.text
    }
} 