import UIKit

class TextPostCell: FeedItemCell {
    override func configure(with viewModel: FeedItemViewModel) {
        super.configure(with: viewModel)
        
        // Text posts don't need additional configuration
        // All text content is handled by the base class
    }
} 