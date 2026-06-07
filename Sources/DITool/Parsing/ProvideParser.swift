import SwiftSyntax

class ProvideParser {

    func parse(variableDecl: VariableDeclSyntax) -> RawProvide? {
        guard let provideKind = provideKind(attributes: variableDecl.attributes),
              let dependency = DependencyParser().parse(variableDecl: variableDecl)
        else { return nil }
        return RawProvide(
            kind: provideKind,
            dependency: dependency
        )
    }

}

private extension ProvideParser {
    
    func provideKind(attributes: AttributeListSyntax) -> RawProvide.Kind? {
        guard let provideAttribute = attributes.first(where: { $0.as(AttributeSyntax.self)?.isProvide ?? false })?.as(AttributeSyntax.self) else { return nil }
        guard let firstArgument = provideAttribute.arguments?.as(LabeledExprListSyntax.self)?.first else { return nil }
        guard let label = firstArgument.label?.text else { return nil }

        let expression = firstArgument.expression.trimmedDescription

        switch label {
        case "just": return .just(expression: expression)
        case "injected":
            let splitedExpression = expression.split(separator: ".")
            return .injected(requesterName: String(splitedExpression[splitedExpression.count - 2]))
        default: return nil
        }
    }

}

private extension AttributeSyntax {

    var isProvide: Bool {
        attributeName.as(IdentifierTypeSyntax.self)?.name.text == "Provide"
    }

}


class DependencyParser {

    func parse(variableDecl: VariableDeclSyntax) -> RawDependency? {
        guard let binding = variableDecl.bindings.first,
              let pattern = binding.pattern.as(IdentifierPatternSyntax.self),
              let type = binding.typeAnnotation?.type.trimmedDescription
        else { return nil }
        let name = pattern.identifier.text
        return RawDependency(name: name, type: type)
    }

}
