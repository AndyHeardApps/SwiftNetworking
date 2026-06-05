import Foundation

struct ConcreteRequest: ~Copyable {
    
    // MARK: - Properties
    var url: BaseURL?
    var method: Method
    var headers: Headers?
    var path: Path?
    var query: Query?
    var timeoutInterval: Duration?
    var resourceTimeout: Duration?
    var body: RequestBody?
    var cachePolicy: CachePolicy?
    var redirectPolicy: RedirectPolicy?
    var id: String?

    // MARK: - Initializers
    init() {

        self.url = nil
        self.method = .get
        self.headers = nil
        self.path = nil
        self.query = nil
        self.timeoutInterval = nil
        self.resourceTimeout = nil
        self.body = nil
        self.cachePolicy = nil
        self.redirectPolicy = nil
        self.id = nil
    }

    init(
        url: BaseURL? = nil,
        method: Method = .get,
        headers: Headers? = nil,
        path: Path? = nil,
        query: Query? = nil,
        timeoutInterval: Duration? = nil,
        resourceTimeout: Duration? = nil,
        body: RequestBody? = nil,
        cachePolicy: CachePolicy? = nil,
        redirectPolicy: RedirectPolicy? = nil,
        id: String? = nil
    ) {

        self.url = url
        self.method = method
        self.headers = headers
        self.path = path
        self.query = query
        self.timeoutInterval = timeoutInterval
        self.resourceTimeout = resourceTimeout
        self.body = body
        self.cachePolicy = cachePolicy
        self.redirectPolicy = redirectPolicy
        self.id = id
    }
}

// MARK: - Custom string convertible
extension ConcreteRequest {

    var description: String {

        """
        ConcreteRequest {
            url: \(url?.description.newlined().inset(by: 1), default: "nil")
            method: \(method.description.newlined().inset(by: 1))
            headers: \(headers?.description.newlined().inset(by: 1), default: "nil")
            path: \(path?.description.newlined().inset(by: 1), default: "nil")
            query: \(query?.description.newlined().inset(by: 1), default: "nil")
            timeoutInterval: \(timeoutInterval?.description.newlined().inset(by: 1), default: "nil")
            resourceTimeout: \(resourceTimeout?.description.newlined().inset(by: 1), default: "nil")
            body: \(body?.description.newlined().inset(by: 1), default: "nil")
            cachePolicy: \(cachePolicy?.description.newlined().inset(by: 1), default: "nil")
            redirectPolicy: \(redirectPolicy?.description.newlined().inset(by: 1), default: "nil")
            id: \(id, default: "nil")
        }
        """
    }
}
