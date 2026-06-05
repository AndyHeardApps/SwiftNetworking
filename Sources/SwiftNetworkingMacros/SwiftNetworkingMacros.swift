import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
internal struct NetworkingClientMacros: CompilerPlugin {

    internal let providingMacros: [any Macro.Type] = [
        URLMacro.self,
        ConfigEntryMacro.self,
        PreferenceEntryMacro.self
    ]
}
