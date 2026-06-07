import SwiftSyntax

final class RequesterParser {

    func parse(declSyntax: DeclSyntax) -> RawRequester? {
        guard let classDecl = declSyntax.as(ClassDeclSyntax.self)
        else { return nil }
        return parseClass(classDecl: classDecl)
    }

}

private extension RequesterParser {

    func parseClass(classDecl: ClassDeclSyntax) -> RawRequester? {
        let name = classDecl.name.text
        var dependencies: [RawDependency] = []

        for member in classDecl.memberBlock.members {
            guard let initializerDecl = member.decl.as(InitializerDeclSyntax.self) else { continue }
            guard initializerDecl.isInject else { continue }
            dependencies = parseDependencies(initializerDecl: initializerDecl)
            break
        }

        return RawRequester(
            name: name,
            dependencies: dependencies
        )
    }

    func parseDependencies(initializerDecl: InitializerDeclSyntax) -> [RawDependency] {
        initializerDecl.signature.parameterClause.parameters.map { parameter in
            RawDependency(
                name: parameter.firstName.text,
                type: parameter.type.trimmedDescription
            )
        }
    }

}

private extension InitializerDeclSyntax {
    var isInject: Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.isInject == true }
    }
}

private extension AttributeSyntax {
    var isInject: Bool {
        guard let name = attributeName.as(IdentifierTypeSyntax.self)?.name.text else { return false }
        switch name {
        case "Inject": return true
        default: return false
        }
    }
}
