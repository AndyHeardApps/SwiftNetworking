
extension String {
    
    func inset(by tabCount: Int) -> String {

        let prefix = String(
            repeating: "\t",
            count: tabCount
        )
        return components(separatedBy: .newlines)
            .map {
                prefix + $0
            }
            .joined(separator: "\n")
    }
    
    func newlined() -> String {
        "\n" + self
    }
}
