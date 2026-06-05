import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics

struct ConfigEntryMacro: AccessorMacro, PeerMacro {

    static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {

        guard isInConfigurationValuesExtension(context) else {
            return []
        }

        guard
            let varDecl = declaration.as(VariableDeclSyntax.self),
            let binding = varDecl.bindings.first,
            let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
        else {
            throw Diagnostic.notAVariable
        }

        return [
            """
            get {
                self[__ConfigEntryKey_\(raw: name).self]
            }
            """,
            """
            set {
                self[__ConfigEntryKey_\(raw: name).self] = newValue
            }
            """
        ]
    }

    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {

        guard isInConfigurationValuesExtension(context) else {
            context.diagnose(
                .init(
                    node: Syntax(node),
                    message: Diagnostic.notInConfigurationValuesExtension
                )
            )
            return []
        }

        guard
            let varDecl = declaration.as(VariableDeclSyntax.self),
            let binding = varDecl.bindings.first,
            let name = binding.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
        else {
            throw Diagnostic.notAVariable
        }

        guard let type = binding.typeAnnotation?.type else {
            context.diagnose(.init(node: Syntax(declaration), message: Diagnostic.missingTypeAnnotation))
            return []
        }

        guard let initializer = binding.initializer?.value else {
            context.diagnose(.init(node: Syntax(declaration), message: Diagnostic.missingInitializer))
            return []
        }

        return [
            """
            fileprivate enum __ConfigEntryKey_\(raw: name): ConfigurationKey {
                fileprivate static let defaultValue: \(type.trimmed) = \(initializer)
            }
            """
        ]
    }
}

// MARK: - Helpers
extension ConfigEntryMacro {

    private static func isInConfigurationValuesExtension(_ context: some MacroExpansionContext) -> Bool {

        context.lexicalContext.contains { syntax in
            guard let ext = syntax.as(ExtensionDeclSyntax.self) else { return false }
            return ext.extendedType.trimmedDescription == "ConfigurationValues"
        }
    }
}

// MARK: - Diagnostic
extension ConfigEntryMacro {

    enum Diagnostic: Error {

        // MARK: Cases
        case notAVariable
        case missingTypeAnnotation
        case missingInitializer
        case notInConfigurationValuesExtension
    }
}

// MARK: - Diagnostic message
extension ConfigEntryMacro.Diagnostic: DiagnosticMessage {

    var message: String {

        switch self {
        case .notAVariable:
            "@ConfigEntry can only be applied to a variable declaration."
        case .missingTypeAnnotation:
            "@ConfigEntry requires an explicit type annotation."
        case .missingInitializer:
            "@ConfigEntry requires a default value initializer."
        case .notInConfigurationValuesExtension:
            "@ConfigEntry can only be used inside an extension of ConfigurationValues."
        }
    }

    var diagnosticID: MessageID {

        MessageID(
            domain: "SwiftNetworkingMacros",
            id: "ConfigEntryMacro.\(self)"
        )
    }

    var severity: DiagnosticSeverity {
        .error
    }
}
