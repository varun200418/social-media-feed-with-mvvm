import UIKit
import Combine

class FeedItemCell: UITableViewCell {
    let avatarImageView = UIImageView()
    let usernameLabel = UILabel()
    let timestampLabel = UILabel()
    let contentLabel = UILabel()
    let engagementStackView = UIStackView()
    
    var cancellables = Set<AnyCancellable>()
    var viewModel: FeedItemViewModel?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .systemBackground
        
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        avatarImageView.layer.cornerRadius = 20
        avatarImageView.backgroundColor = .systemGray5
        
        usernameLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        usernameLabel.textColor = .label
        
        timestampLabel.font = .systemFont(ofSize: 14, weight: .regular)
        timestampLabel.textColor = .secondaryLabel
        
        contentLabel.font = .systemFont(ofSize: 16, weight: .regular)
        contentLabel.textColor = .label
        contentLabel.numberOfLines = 0
        contentLabel.lineBreakMode = .byWordWrapping
        
        engagementStackView.axis = .horizontal
        engagementStackView.spacing = 16
        engagementStackView.distribution = .fillEqually
        
        [avatarImageView, usernameLabel, timestampLabel, contentLabel, engagementStackView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            avatarImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            avatarImageView.widthAnchor.constraint(equalToConstant: 40),
            avatarImageView.heightAnchor.constraint(equalToConstant: 40),
            
            usernameLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 12),
            usernameLabel.topAnchor.constraint(equalTo: avatarImageView.topAnchor),
            usernameLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -16),
            
            timestampLabel.leadingAnchor.constraint(equalTo: usernameLabel.leadingAnchor),
            timestampLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 2),
            timestampLabel.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -16),
            
            contentLabel.leadingAnchor.constraint(equalTo: usernameLabel.leadingAnchor),
            contentLabel.topAnchor.constraint(equalTo: timestampLabel.bottomAnchor, constant: 8),
            contentLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            engagementStackView.leadingAnchor.constraint(equalTo: contentLabel.leadingAnchor),
            engagementStackView.topAnchor.constraint(equalTo: contentLabel.bottomAnchor, constant: 12),
            engagementStackView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -16),
            engagementStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    func configure(with viewModel: FeedItemViewModel) {
        self.viewModel = viewModel
        cancellables.removeAll()
        
        let post = viewModel.post
        
        usernameLabel.text = post.user.displayName
        timestampLabel.text = post.formattedTimestamp
        contentLabel.text = post.content.text
        
        setupEngagementMetrics(post.engagementMetrics)
        loadAvatarImage(from: post.user.avatarURL)
    }
    
    private func setupEngagementMetrics(_ metrics: EngagementMetrics) {
        engagementStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let likeButton = createEngagementButton(icon: "heart", count: metrics.likes, color: .systemRed)
        let commentButton = createEngagementButton(icon: "message", count: metrics.comments, color: .systemBlue)
        let shareButton = createEngagementButton(icon: "square.and.arrow.up", count: metrics.shares, color: .systemGreen)
        let viewButton = createEngagementButton(icon: "eye", count: metrics.views, color: .systemGray)
        
        [likeButton, commentButton, shareButton, viewButton].forEach {
            engagementStackView.addArrangedSubview($0)
        }
    }
    
    private func createEngagementButton(icon: String, count: Int, color: UIColor) -> UIButton {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: icon), for: .normal)
        button.setTitle(" \(count)", for: .normal)
        button.tintColor = color
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.contentHorizontalAlignment = .left
        return button
    }
    
    private func loadAvatarImage(from url: URL?) {
        guard let url = url else {
            avatarImageView.image = UIImage(systemName: "person.circle.fill")
            avatarImageView.tintColor = .systemGray3
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .map(UIImage.init)
            .replaceError(with: UIImage(systemName: "person.circle.fill"))
            .receive(on: DispatchQueue.main)
            .assign(to: \.image, on: avatarImageView)
            .store(in: &cancellables)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        cancellables.removeAll()
        viewModel = nil
        avatarImageView.image = nil
        engagementStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
    }
} 