import SwiftNetworking

struct RequestSnapshot {

    // MARK: - Properties
    var url: BaseURL? = nil
    var method: Method = .get
    var headers: Headers? = nil
    var path: Path? = nil
    var query: Query? = nil
    var timeoutInterval: Duration? = nil
    var cachePolicy: CachePolicy? = nil
    var body: BodyAssertion = .none
}
