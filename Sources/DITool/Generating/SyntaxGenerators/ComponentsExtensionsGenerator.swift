import SwiftSyntax
import SwiftSyntaxBuilder

final class ComponentsExtensionsGenerator {

    func generateSyntax(
        componentsForest: ComponentsForest
    ) -> [ExtensionDeclSyntax] {
        return componentsForest.dfs.reversed().map { componentNode in
            let component = componentNode.value
            let children = componentsForest.children(of: componentNode)

            let inheritClause: InheritanceClauseSyntax? = children.isEmpty ? nil :
                InheritanceClauseSyntax {
                    for child in children {
                        InheritedTypeSyntax(
                            type: TypeSyntax(stringLiteral: "\(child.name).Parent")
                        )
                    }
                }
            return DeclSyntax(
                """
                extension \(raw: component.name) \(inheritClause) {
                    \(extensionMembers(for: component))
                } 
                """
            ).cast(ExtensionDeclSyntax.self)

            return ExtensionDeclSyntax(
                extendedType: IdentifierTypeSyntax(name: .identifier(component.name)),
                inheritanceClause: inheritClause,
                memberBlock: extensionMembers(for: component)
            )
        }
    }

}

private extension ComponentsExtensionsGenerator {

    func extensionMembers(for component: Component) -> MemberBlockSyntax {
        MemberBlockSyntax {
            if !component.isRoot {
                parentProtocol(for: component)
                parentExtractors(for: component)
            }
            provideMethods(for: component)
        }
    }

    func parentProtocol(for component: Component) -> ProtocolDeclSyntax {
        ProtocolDeclSyntax(
            name: .identifier("Parent"),
            memberBlock: MemberBlockSyntax {
                for dependency in component.deps {
                    DeclSyntax(stringLiteral: "var \(dependency.name): \(dependency.type) { get }")
                }
            }
        )
    }

    func parentExtractors(for component: Component) -> [VariableDeclSyntax] {
        return component.deps.map { dependency in
            DeclSyntax(
                stringLiteral: "var \(dependency.name): \(dependency.type) { _parent.\(dependency.name) }"
            ).cast(VariableDeclSyntax.self)
        }
    }

    func provideMethods(for component: Component) -> [FunctionDeclSyntax] {
        return component.provides.map { provide in
            let expression = switch provide.kind {
            case let .just(expression): expression

            case let .injected(requester):
                """
                \(requester.name)(
                    \(requester.dependencies.map({ "\($0.name): \($0.name)" }).joined(separator: "\n"))
                )
                """
            }
            return DeclSyntax(stringLiteral:
                """
                func provide\(provide.dependency.name.uppercasedFirstLetter())() -> \(provide.dependency.type) {
                \(expression)
                }
                """
            ).cast(FunctionDeclSyntax.self)
        }
    }

}

extension ComponentsForest {
    func children(of node: Node) -> [(Value)] {
        return node.incomingEdges.map { getNode(by: $0.neighbourKey)!.value }
    }
}

extension String {

    func uppercasedFirstLetter() -> String {
        let dropped = dropFirst()
        let firstLetter = first!
        return firstLetter.uppercased() + dropped
    }

}
