import UIKit
import Combine

class ImagePostCell: FeedItemCell {
    let postImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 8
        imageView.backgroundColor = .systemGray6
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }()
    
    override func setupUI() {
        super.setupUI()
        contentView.addSubview(postImageView)
    }
    
    override func setupConstraints() {
        super.setupConstraints()
        
        // Update content label bottom constraint
        contentLabel.bottomAnchor.constraint(equalTo: postImageView.topAnchor, constant: -8).isActive = true
        
        // Add image constraints
        NSLayoutConstraint.activate([
            postImageView.leadingAnchor.constraint(equalTo: contentLabel.leadingAnchor),
            postImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            postImageView.topAnchor.constraint(equalTo: contentLabel.bottomAnchor, constant: 8),
            postImageView.heightAnchor.constraint(equalTo: postImageView.widthAnchor, multiplier: 0.75), // 4:3 aspect ratio
            postImageView.bottomAnchor.constraint(equalTo: engagementStackView.topAnchor, constant: -12)
        ])
    }
    
    override func configure(with viewModel: FeedItemViewModel) {
        super.configure(with: viewModel)
        
        guard case .image(_, let imageURL) = viewModel.post.content else { return }
        
        // Load image
        URLSession.shared.dataTaskPublisher(for: imageURL)
            .map(\.data)
            .map(UIImage.init)
            .replaceError(with: UIImage(systemName: "photo"))
            .receive(on: DispatchQueue.main)
            .assign(to: \.image, on: postImageView)
            .store(in: &cancellables)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        postImageView.image = nil
    }
} 