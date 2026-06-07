import SwiftSyntax
import SwiftSyntaxMacros

struct ProvideMacro: AccessorMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingAccessorsOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AccessorDeclSyntax] {
        guard let variableDecl = declaration.as(VariableDeclSyntax.self),
              let pattern = variableDecl.pattern
        else { fatalError("Wrong format!") }
        let dependencyName = pattern.identifier.text

        return [
            AccessorDeclSyntax(stringLiteral:
                """
                get {
                    if let _\(dependencyName) {
                        return _\(dependencyName)
                    } else {
                        let impl = provide\(dependencyName.uppercasedFirstLetter())()
                        _\(dependencyName) = impl
                        return impl
                    }
                }
                """
            )
        ]
    }
}

extension ProvideMacro: PeerMacro {
    static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let variableDecl = declaration.as(VariableDeclSyntax.self),
              let dependencyType = variableDecl.type,
              let pattern = variableDecl.pattern
        else { fatalError("Wrong format!") }
        let dependencyName = pattern.identifier.text

        return [
            DeclSyntax(stringLiteral:
                "private var _\(dependencyName): \(dependencyType)?"
            ),
        ]
    }
}

extension String {

    func uppercasedFirstLetter() -> String {
        let dropped = dropFirst()
        let firstLetter = first!
        return firstLetter.uppercased() + dropped
    }

}

extension VariableDeclSyntax {
    var pattern: IdentifierPatternSyntax? {
        guard let binding = bindings.first else { return nil }
        return binding.pattern.as(IdentifierPatternSyntax.self)
    }

    var type: TypeSyntax? {
        guard let binding = bindings.first else { return nil }
        return binding.typeAnnotation?.type
    }
}
