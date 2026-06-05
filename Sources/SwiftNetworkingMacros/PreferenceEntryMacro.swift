import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics

struct PreferenceEntryMacro: AccessorMacro, PeerMacro {

    static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {

        guard isInPreferenceValuesExtension(context) else {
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
                self[__PreferenceEntryKey_\(raw: name).self]
            }
            """,
            """
            set {
                self[__PreferenceEntryKey_\(raw: name).self] = newValue
            }
            """
        ]
    }

    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {

        guard isInPreferenceValuesExtension(context) else {
            context.diagnose(
                .init(
                    node: Syntax(node),
                    message: Diagnostic.notInPreferenceValuesExtension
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
            fileprivate enum __PreferenceEntryKey_\(raw: name): PreferenceKey {
                fileprivate static let defaultValue: \(type.trimmed) = \(initializer)
            }
            """
        ]
    }
}

// MARK: - Helpers
extension PreferenceEntryMacro {

    private static func isInPreferenceValuesExtension(_ context: some MacroExpansionContext) -> Bool {

        context.lexicalContext.contains { syntax in
            guard let ext = syntax.as(ExtensionDeclSyntax.self) else { return false }
            return ext.extendedType.trimmedDescription == "PreferenceValues"
        }
    }
}

// MARK: - Diagnostic
extension PreferenceEntryMacro {

    enum Diagnostic: Error {

        // MARK: Cases
        case notAVariable
        case missingTypeAnnotation
        case missingInitializer
        case notInPreferenceValuesExtension
    }
}

// MARK: - Diagnostic message
extension PreferenceEntryMacro.Diagnostic: DiagnosticMessage {

    var message: String {

        switch self {
        case .notAVariable:
            "@PreferenceEntry can only be applied to a variable declaration."
        case .missingTypeAnnotation:
            "@PreferenceEntry requires an explicit type annotation."
        case .missingInitializer:
            "@PreferenceEntry requires a default value initializer."
        case .notInPreferenceValuesExtension:
            "@PreferenceEntry can only be used inside an extension of PreferenceValues."
        }
    }

    var diagnosticID: MessageID {

        MessageID(
            domain: "SwiftNetworkingMacros",
            id: "PreferenceEntryMacro.\(self)"
        )
    }

    var severity: DiagnosticSeverity {
        .error
    }
}
