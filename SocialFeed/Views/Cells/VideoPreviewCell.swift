import UIKit
import Combine

class VideoPreviewCell: FeedItemCell {
    let thumbnailImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .systemGray6
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    let playButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "play.circle.fill"), for: .normal)
        button.tintColor = .white
        button.backgroundColor = UIColor.black.withAlphaComponent(0.3)
        button.layer.cornerRadius = 30
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    override func setupUI() {
        super.setupUI()
        contentView.addSubview(thumbnailImageView)
        contentView.addSubview(playButton)
    }
    
    override func setupConstraints() {
        super.setupConstraints()
        
        // Update content label bottom constraint
        contentLabel.bottomAnchor.constraint(equalTo: thumbnailImageView.topAnchor, constant: -8).isActive = true
        
        // Add thumbnail constraints
        NSLayoutConstraint.activate([
            thumbnailImageView.leadingAnchor.constraint(equalTo: contentLabel.leadingAnchor),
            thumbnailImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            thumbnailImageView.topAnchor.constraint(equalTo: contentLabel.bottomAnchor, constant: 8),
            thumbnailImageView.heightAnchor.constraint(equalTo: thumbnailImageView.widthAnchor, multiplier: 0.75), // 4:3 aspect ratio
            thumbnailImageView.bottomAnchor.constraint(equalTo: engagementStackView.topAnchor, constant: -12),
            
            playButton.centerXAnchor.constraint(equalTo: thumbnailImageView.centerXAnchor),
            playButton.centerYAnchor.constraint(equalTo: thumbnailImageView.centerYAnchor),
            playButton.widthAnchor.constraint(equalToConstant: 60),
            playButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    override func configure(with viewModel: FeedItemViewModel) {
        super.configure(with: viewModel)
        
        guard case .video(_, let thumbnailURL, let videoURL) = viewModel.post.content else { return }
        
        // Load thumbnail
        URLSession.shared.dataTaskPublisher(for: thumbnailURL)
            .map(\.data)
            .map(UIImage.init)
            .replaceError(with: UIImage(systemName: "video"))
            .receive(on: DispatchQueue.main)
            .assign(to: \.image, on: thumbnailImageView)
            .store(in: &cancellables)
        
        // Setup play button action
        playButton.addTarget(self, action: #selector(playButtonTapped), for: .touchUpInside)
    }
    
    @objc private func playButtonTapped() {
        guard case .video(_, _, let videoURL) = viewModel?.post.content else { return }
        
        // In a real app, you would handle video playback here
        print("Play video: \(videoURL)")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        thumbnailImageView.image = nil
        playButton.removeTarget(self, action: #selector(playButtonTapped), for: .touchUpInside)
    }
} 