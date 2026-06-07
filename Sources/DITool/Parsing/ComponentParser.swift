import SwiftSyntax

class ComponentParser {

    func parse(declSyntax: DeclSyntaxProtocol) -> RawComponent? {
        guard isComponent(declSyntax: declSyntax)
        else { return nil }

        if let classDecl = declSyntax.as(ClassDeclSyntax.self) {
            return parseClass(classDecl: classDecl)
        } else {
            return nil
        }
    }

}

private extension ComponentParser {

    func isComponent(declSyntax: DeclSyntaxProtocol) -> Bool {
        declSyntax.asProtocol(WithAttributesSyntax.self)?.isAnyComponent ?? false
    }

    func parseClass(classDecl: ClassDeclSyntax) -> RawComponent {
        let isRoot = classDecl.isRootComponent
        let name = classDecl.name.text
        var provides: [RawProvide] = []
        var children: [String] = []

        for member in classDecl.memberBlock.members {
            if let parsedProvide = parseProvide(member: member) {
                provides.append(parsedProvide)
            } else if let parsedChildren = parseChildren(member: member) {
                children.append(contentsOf: parsedChildren)
            }
        }

        return RawComponent(
            isRoot: isRoot,
            name: name,
            provides: provides,
            children: children
        )
    }

    func parseProvide(member: MemberBlockItemSyntax) -> RawProvide? {
        guard let variableDecl = member.decl.as(VariableDeclSyntax.self)
        else { return nil }
        return ProvideParser().parse(variableDecl: variableDecl)
    }

    func parseChildren(member: MemberBlockItemSyntax) -> [String]? {
        guard let funcDecl = member.decl.as(FunctionDeclSyntax.self) else { return nil }
        let extractor = ChildrenExtractor(viewMode: .sourceAccurate)
        extractor.walk(funcDecl)
        return extractor.children
    }

    final class ChildrenExtractor: SyntaxVisitor {
        var children: [String] = []

        override func visitPost(_ node: FunctionCallExprSyntax) {
            guard node.arguments.contains(where: { $0.label?.text == "parent" })
            else { return }
            children.append(node.calledExpression.trimmedDescription)
        }
    }

}

private extension WithAttributesSyntax {
    var isAnyComponent: Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.isAnyComponent == true }
    }

    var isRootComponent: Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.isRootComponent == true }
    }
}

private extension AttributeSyntax {
    var isAnyComponent: Bool {
        guard let name = attributeName.as(IdentifierTypeSyntax.self)?.name.text else { return false }
        switch name {
        case "RootComponent", "Component": return true
        default: return false
        }
    }

    var isRootComponent: Bool {
        guard let name = attributeName.as(IdentifierTypeSyntax.self)?.name.text else { return false }
        switch name {
        case "RootComponent": return true
        default: return false
        }
    }
}
