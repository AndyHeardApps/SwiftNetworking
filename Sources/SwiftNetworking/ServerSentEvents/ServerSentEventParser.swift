struct ServerSentEventParser {

    // MARK: - Properties
    private(set) var lastEventID: ServerSentEvent.ID?

    private var eventType: ServerSentEvent.EventType?
    private var dataLines: [String]
    private var retry: Duration?

    // MARK: - Initializer
    init() {

        self.lastEventID = nil
        self.eventType = nil
        self.dataLines = []
        self.retry = nil
    }
}

// MARK: - Parsing
extension ServerSentEventParser {

    mutating func consume(_ line: String) -> ServerSentEvent? {

        guard !line.isEmpty else {
            return dispatch()
        }

        guard !line.hasPrefix(":") else {
            return nil
        }

        let (field, value) = Self.split(line)

        switch field {
        case "event":
            eventType = ServerSentEvent.EventType(value)
        case "data":
            dataLines.append(value)
        case "id":
            if !value.contains("\0") {
                lastEventID = ServerSentEvent.ID(value)
            }
        case "retry":
            if !value.isEmpty,
               value.allSatisfy({ $0.isASCII && $0.isNumber }),
               let milliseconds = Int(value) {
                retry = .milliseconds(milliseconds)
            }
        default:
            break
        }

        return nil
    }
}

// MARK: - Dispatch
private extension ServerSentEventParser {

    mutating func dispatch() -> ServerSentEvent? {

        defer {
            eventType = nil
            dataLines = []
            retry = nil
        }

        guard !dataLines.isEmpty else {
            return nil
        }

        return ServerSentEvent(
            id: lastEventID,
            event: eventType,
            data: dataLines.joined(separator: "\n"),
            retry: retry
        )
    }

    static func split(_ line: String) -> (field: String, value: String) {

        guard let colonIndex = line.firstIndex(of: ":") else {
            return (line, "")
        }

        let field = String(line[line.startIndex..<colonIndex])
        var valueStart = line.index(after: colonIndex)

        if valueStart < line.endIndex, line[valueStart] == " " {
            valueStart = line.index(after: valueStart)
        }

        return (field, String(line[valueStart..<line.endIndex]))
    }
}
