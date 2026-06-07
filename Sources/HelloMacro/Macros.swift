import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct Macros: CompilerPlugin {
    var providingMacros: [any Macro.Type] {
        [
            AutoConstructorMacro.self,
            ComponentMacro.self,
            DummyMacro.self,
            ProvideMacro.self,
        ]
    }
}
