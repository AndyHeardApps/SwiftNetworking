import Foundation
import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics

struct URLMacro: ExpressionMacro {
    
    static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> ExprSyntax {
        
        guard node.macroName.text == "url" else {
            throw Diagnostic.incorrectMacro
        }
        
        guard
            let stringLiteral = node.arguments.first?.expression.as(StringLiteralExprSyntax.self),
            let string = stringLiteral.representedLiteralValue
        else {
            throw Diagnostic.incorrectArgumentType
        }
        
        guard let urlComponents = URLComponents(string: string) else {
            throw Diagnostic.invalidURL
        }
        
        guard let scheme = urlComponents.scheme else {
            throw Diagnostic.missingScheme
        }
        
        guard let host = urlComponents.host else {
            throw Diagnostic.missingHost
        }
        
        if urlComponents.query != nil {
            context.diagnose(
                .init(
                    node: node,
                    message: Diagnostic.queryWillBeIgnored,
                    highlights: [Syntax(stringLiteral)]
                )
            )
        }

        let initializer =  FunctionCallExprSyntax(
            calledExpression: DeclReferenceExprSyntax(baseName: "BaseURL"),
            leftParen: .leftParenToken(presence: .present),
            arguments: .init {
                LabeledExprSyntax(
                    label: "scheme",
                    expression: StringLiteralExprSyntax(
                        openingQuote: .stringQuoteToken(),
                        segments: [
                            .stringSegment(.init(content: .stringSegment(scheme)))
                        ],
                        closingQuote: .stringQuoteToken()
                    )
                )
                LabeledExprSyntax(
                    label: "host",
                    expression: StringLiteralExprSyntax(
                        openingQuote: .stringQuoteToken(),
                        segments: [
                            .stringSegment(.init(content: .stringSegment(host)))
                        ],
                        closingQuote: .stringQuoteToken()
                    )
                )

                if let port = urlComponents.port {
                    LabeledExprSyntax(
                        label: "port",
                        expression: IntegerLiteralExprSyntax(literal: .integerLiteral(port.description))
                    )
                }

                if !urlComponents.path.isEmpty {
                    LabeledExprSyntax(
                        label: "path",
                        expression: StringLiteralExprSyntax(
                            openingQuote: .stringQuoteToken(),
                            segments: [
                                .stringSegment(.init(content: .stringSegment(urlComponents.path)))
                            ],
                            closingQuote: .stringQuoteToken()
                        )
                    )
                }
            },
            rightParen: .rightParenToken(presence: .present)
        )
        
        return ExprSyntax(initializer)
    }
    
    private static func argument(
        name: String,
        value: String
    ) -> LabeledExprSyntax {

        LabeledExprSyntax(
            label: name,
            expression: StringLiteralExprSyntax(
                openingQuote: .stringQuoteToken(),
                segments: [
                    .stringSegment(.init(content: .stringSegment(value)))
                ],
                closingQuote: .stringQuoteToken()
            )
        )
    }
}

// MARK: - Diagnostic
extension URLMacro {

    enum Diagnostic: Error {

        // MARK: Cases
        case incorrectMacro
        case incorrectArgumentType
        case invalidURL
        case missingScheme
        case missingHost
        case queryWillBeIgnored
    }
}

// MARK: - Diagnostic message
extension URLMacro.Diagnostic: DiagnosticMessage {

    var message: String {

        switch self {
        case .incorrectMacro:
            "Unknown macro name."
        case .incorrectArgumentType:
            "'#url' only accepts a `StringLiteral` parameter."
        case .invalidURL:
            "Provided string is not a valid URL."
        case .missingScheme:
            "No scheme found in URL. Explicitly specify the scheme of your URL such as 'https://'."
        case .missingHost:
            "No host found in URL."
        case .queryWillBeIgnored:
            "Query detected in URL. This will be ignored."
        }
    }
    
    var diagnosticID: MessageID {

        MessageID(
            domain: "SwiftNetworkingMacros",
            id: "URLMacro.\(self)"
        )
    }
    
    var severity: DiagnosticSeverity {

        switch self {
        case .incorrectMacro:
            .error
        case .incorrectArgumentType:
            .error
        case .invalidURL:
            .error
        case .missingScheme:
            .error
        case .missingHost:
            .error
        case .queryWillBeIgnored:
            .warning
        }
    }
}
