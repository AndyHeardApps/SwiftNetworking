
/// A BCP 47 language tag, optionally weighted with a quality factor.
///
/// Weighted tags are used in `Accept-Language` headers to express preference
/// ordering. The quality value is clamped to the range `0...1`.
///
/// ```swift
/// Endpoint()
///     .headers {
///         Headers()
///             .acceptLanguage(.englishUS, .english(weighting: 0.8))
///     }
/// ```
///
/// - SeeAlso: ``Headers/acceptLanguage(_:)-6e0bj``, ``Headers/contentLanguage(_:)-6xh1e``
public struct LanguageTag: Hashable {

    // MARK: - Properties

    /// The BCP 47 language tag string, e.g. `"en-US"`.
    public let rawValue: String

    /// The quality factor (`q` value), or `nil` for the implicit maximum of `1.0`.
    public let weighting: Double?

    // MARK: - Initializer

    /// Creates a `LanguageTag` with an optional quality weighting.
    ///
    /// - Parameters:
    ///   - rawValue: A BCP 47 language tag, e.g. `"en-US"`.
    ///   - weighting: A quality factor in `0...1`, or `nil` for the default priority.
    ///     Values outside the range are clamped.
    public init(
        _ rawValue: String,
        weighting: Double? = nil
    ) {
        self.rawValue = rawValue
        self.weighting = weighting.map { min(max(0, $0), 1) }
    }
}

// MARK: - Expressible by string literal
extension LanguageTag: ExpressibleByStringLiteral {

    /// Creates a `LanguageTag` with no quality weighting from a string literal.
    ///
    /// - Parameter value: A BCP 47 language tag string.
    public init(stringLiteral value: String) {
        self.rawValue = value
        self.weighting = nil
    }
}

// MARK: - Custom string convertible
extension LanguageTag: CustomStringConvertible {

    /// The serialised tag, e.g. `"en-US"` or `"en-US;q=0.8"`.
    public var description: String {

        if let weighting {
            "\(rawValue);q=\(weighting.formatted())"
        } else {
            rawValue
        }
    }
}

// MARK: - Types
extension LanguageTag {

    /// `en` with the specified quality weighting.
    ///
    /// - Parameter weighting: A quality factor in `0...1`.
    public static func english(weighting: Double) -> LanguageTag {
        LanguageTag(
            "en",
            weighting: weighting
        )
    }

    /// `en` with no quality weighting (maximum preference).
    public static var english: LanguageTag {
        LanguageTag("en")
    }

    /// `en-US` with the specified quality weighting.
    ///
    /// - Parameter weighting: A quality factor in `0...1`.
    public static func englishUS(weighting: Double) -> LanguageTag {
        LanguageTag(
            "en-US",
            weighting: weighting
        )
    }

    /// `en-US` with no quality weighting (maximum preference).
    public static var englishUS: LanguageTag {
        LanguageTag("en-US")
    }

    /// `en-GB` with the specified quality weighting.
    ///
    /// - Parameter weighting: A quality factor in `0...1`.
    public static func englishGB(weighting: Double) -> LanguageTag {
        LanguageTag(
            "en-GB",
            weighting: weighting
        )
    }

    /// `en-GB` with no quality weighting (maximum preference).
    public static var englishGB: LanguageTag {
        LanguageTag("en-GB")
    }
}
