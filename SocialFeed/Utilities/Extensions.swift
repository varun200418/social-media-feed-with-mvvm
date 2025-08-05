import UIKit
import Combine

// MARK: - Date Extensions
extension Date {
    /// Format date as relative time (e.g., "2 hours ago")
    var relativeTimeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Format date as short string (e.g., "Mar 15")
    var shortDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: self)
    }
}

// MARK: - String Extensions
extension String {
    /// Truncate string to specified length with ellipsis
    func truncated(to length: Int) -> String {
        if self.count <= length {
            return self
        }
        return String(self.prefix(length)) + "..."
    }
    
    /// Check if string contains any of the given substrings
    func containsAny(of substrings: [String]) -> Bool {
        return substrings.contains { self.contains($0) }
    }
}

// MARK: - UIImageView Extensions
extension UIImageView {
    /// Load image from URL with Combine
    func loadImage(from url: URL?) -> AnyCancellable? {
        guard let url = url else {
            self.image = UIImage(systemName: "photo")
            return nil
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .map(UIImage.init)
            .replaceError(with: UIImage(systemName: "photo"))
            .receive(on: DispatchQueue.main)
            .assign(to: \.image, on: self)
    }
    
    /// Load image with placeholder and error handling
    func loadImageWithPlaceholder(from url: URL?, placeholder: UIImage? = UIImage(systemName: "photo")) -> AnyCancellable? {
        self.image = placeholder
        
        guard let url = url else {
            return nil
        }
        
        return URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .map(UIImage.init)
            .replaceError(with: placeholder)
            .receive(on: DispatchQueue.main)
            .assign(to: \.image, on: self)
    }
}

// MARK: - UITableView Extensions
extension UITableView {
    /// Register cell class with automatic reuse identifier
    func register<T: UITableViewCell>(_ cellClass: T.Type) {
        register(cellClass, forCellReuseIdentifier: String(describing: cellClass))
    }
    
    /// Dequeue cell with automatic type casting
    func dequeueReusableCell<T: UITableViewCell>(_ cellClass: T.Type, for indexPath: IndexPath) -> T {
        guard let cell = dequeueReusableCell(withIdentifier: String(describing: cellClass), for: indexPath) as? T else {
            fatalError("Could not dequeue cell of type \(T.self)")
        }
        return cell
    }
}

// MARK: - UIViewController Extensions
extension UIViewController {
    /// Show alert with title, message, and actions
    func showAlert(title: String, message: String, actions: [UIAlertAction] = []) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        
        if actions.isEmpty {
            alert.addAction(UIAlertAction(title: "OK", style: .default))
        } else {
            actions.forEach { alert.addAction($0) }
        }
        
        present(alert, animated: true)
    }
    
    /// Show loading indicator
    func showLoadingIndicator() {
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.tag = 999
        activityIndicator.center = view.center
        activityIndicator.startAnimating()
        view.addSubview(activityIndicator)
    }
    
    /// Hide loading indicator
    func hideLoadingIndicator() {
        view.viewWithTag(999)?.removeFromSuperview()
    }
}

// MARK: - Publisher Extensions
extension Publisher {
    /// Handle errors and show alert in view controller
    func handleError(in viewController: UIViewController) -> AnyPublisher<Output, Never> {
        return self
            .catch { error in
                viewController.showAlert(
                    title: "Error",
                    message: error.localizedDescription
                )
                return Empty()
            }
            .eraseToAnyPublisher()
    }
    
    /// Retry with exponential backoff
    func retryWithBackoff<T: Publisher>(
        retries: Int = 3,
        delay: TimeInterval = 1.0,
        multiplier: Double = 2.0
    ) -> AnyPublisher<Output, Failure> where T.Output == Output, T.Failure == Failure {
        return self
            .catch { error -> AnyPublisher<Output, Failure> in
                guard retries > 0 else {
                    return Fail(error: error).eraseToAnyPublisher()
                }
                
                return Just(())
                    .delay(for: .seconds(delay), scheduler: DispatchQueue.main)
                    .flatMap { _ in
                        self.retryWithBackoff(
                            retries: retries - 1,
                            delay: delay * multiplier,
                            multiplier: multiplier
                        )
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - Combine Extensions
extension AnyCancellable {
    /// Store in a set with automatic cleanup
    func store(in set: inout Set<AnyCancellable>) {
        set.insert(self)
    }
}

// MARK: - DispatchQueue Extensions
extension DispatchQueue {
    /// Debounce a publisher
    func debounce<T: Publisher>(
        for interval: TimeInterval
    ) -> AnyPublisher<T.Output, T.Failure> where T.Failure == Never {
        return self
            .debounce(for: .seconds(interval), scheduler: self)
            .eraseToAnyPublisher()
    }
}

// MARK: - NotificationCenter Extensions
extension NotificationCenter {
    /// Publisher for notification
    func publisher(for name: Notification.Name, object: Any? = nil) -> AnyPublisher<Notification, Never> {
        return NotificationCenter.default.publisher(for: name, object: object)
            .eraseToAnyPublisher()
    }
} 