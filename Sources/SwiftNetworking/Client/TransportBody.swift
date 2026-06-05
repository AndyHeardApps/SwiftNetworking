import Foundation

/// A marker protocol for the two response-body content types: `Data` and `URL`.
///
/// `ClientModifier/intercept(_:next:)` is generic over `TransportBody` so the same
/// interceptor can handle both data and download tasks. Foundation's `Data` and `URL`
/// already conform; you do not typically need to add new conformances.
///
/// - SeeAlso: ``ClientModifier``
public protocol TransportBody {

    // MARK: - Properties

    /// A human-readable description of the body, used in logging.
    var transportDescription: String { get }
}

// MARK: - Data
extension Data: TransportBody {

    public var transportDescription: String {
        String(
            decoding: self,
            as: UTF8.self
        )
    }
}

// MARK: - URL
extension URL: TransportBody {

    public var transportDescription: String {
        path
    }
}
