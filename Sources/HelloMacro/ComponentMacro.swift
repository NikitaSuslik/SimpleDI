import SwiftSyntax
import SwiftSyntaxMacros

struct ComponentMacro: MemberMacro {

    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard node.isComponent else { return [] }
        return [
            DeclSyntax(
                """
                init(parent: Parent) {
                    self._parent = parent
                }
                """
            ),
            DeclSyntax("let _parent: Parent")
        ]
    }

}

extension AttributeSyntax {
    var isComponent: Bool {
        attributeName.as(IdentifierTypeSyntax.self)?.name.text == "Component"
    }
}

final class Person {
    let name: String
    let secondName: String

/// generatedByMacro start
    internal init(name: String, secondName: String) {
        self.name = name
        self.secondName = secondName
    }
/// generatedByMacro end
}
