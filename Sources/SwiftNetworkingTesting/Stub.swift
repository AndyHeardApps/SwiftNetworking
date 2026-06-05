import SwiftNetworking

struct Stub<Payload> {

    // MARK: - Properties
    let matcher: RequestMatcher
    private var responses: [Payload]
    private var index: Int

    // MARK: - Initializer
    init(
        matcher: RequestMatcher,
        responses: [Payload]
    ) {

        self.matcher = matcher
        self.responses = responses
        self.index = 0
    }

    // MARK: - Matching
    func matches(_ request: PreparedRequest) -> Bool {
        matcher.matches(request)
    }

    var isExhausted: Bool {
        responses.isEmpty
    }

    // MARK: - Consuming
    mutating func next() -> Payload? {

        guard !responses.isEmpty else {
            return nil
        }

        let response = responses[index]
        if index < responses.count - 1 {
            index += 1
        }
        return response
    }
}
