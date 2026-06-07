import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

struct AutoConstructorMacro: MemberMacro {

    static var formatMode: FormatMode { .disabled }

    static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {

        let accessLevel = defineAccessLevel(declaration: declaration)
        let parameters = defineParameters(declaration: declaration)
        let constructor = createConstructor(accessLevel: accessLevel, parameters: parameters)

        return [DeclSyntax(constructor)]
    }

}

private extension AutoConstructorMacro {

    enum AccessLevel {
        case `public`, `internal`
    }

    struct MethodParameter {
        let label: String
        let type: String
    }

    static func defineAccessLevel(declaration: DeclGroupSyntax) -> AccessLevel {
        for modifier in declaration.modifiers {
            switch modifier.name.text {
            case "public": return .public
            case "internal": return .internal
            default: continue
            }
        }
        return .internal
    }

    static func defineParameters(declaration: DeclGroupSyntax) -> [MethodParameter] {
        declaration.memberBlock.members.compactMap { member -> MethodParameter? in
            guard let variableDecl = member.decl.as(VariableDeclSyntax.self) else { return nil }
            guard let binding = variableDecl.bindings.first else { return nil }
            guard binding.initializer == nil else { return nil }
            guard let pattern = binding.pattern.as(IdentifierPatternSyntax.self) else { return nil }
            guard let type = binding.typeAnnotation?.type.trimmedDescription else { return nil }
            let label = pattern.identifier.text
            return MethodParameter(label: label, type: type)
        }
    }

    static func createConstructor(accessLevel: AccessLevel, parameters: [MethodParameter]) -> InitializerDeclSyntax {

        let parameterClause = FunctionParameterClauseSyntax(
            parameters: FunctionParameterListSyntax(
                parameters.enumerated().map { index, parameter in
                    FunctionParameterSyntax(
                        firstName: .identifier(parameter.label),
                        colon: .colonToken(trailingTrivia: .space),
                        type: IdentifierTypeSyntax(name: .identifier(parameter.type)),
                        trailingComma: index == parameters.count - 1 ? nil : .commaToken(trailingTrivia: .space)
                    )
                }
            )
        )

        let signature = FunctionSignatureSyntax(parameterClause: parameterClause)

        let body = CodeBlockSyntax(
            statements: CodeBlockItemListSyntax(
                parameters.enumerated().map { index, parameter in
                    CodeBlockItemSyntax(item: .expr(
                        ExprSyntax(
                            InfixOperatorExprSyntax(
                                leadingTrivia: [.newlines(1), .spaces(4)],
                                leftOperand: MemberAccessExprSyntax(
                                    base: DeclReferenceExprSyntax(baseName: .keyword(.`self`)),
                                    name: .identifier(parameter.label)
                                ),
                                operator: AssignmentExprSyntax(leadingTrivia: .space, trailingTrivia: .space),
                                rightOperand: DeclReferenceExprSyntax(
                                    baseName: .identifier(parameter.label)
                                ),
                            )
                        )
                    ))
                }
            ),
            rightBrace: .rightBraceToken(leadingTrivia: .newline)
        )

        return InitializerDeclSyntax(
            modifiers: [accessLevel.modifier],
            signature: signature,
            body: body
        )
    }

}

private extension AutoConstructorMacro.AccessLevel {

    var modifier: DeclModifierSyntax {
        switch self {
        case .public:
            DeclModifierSyntax(name: .keyword(.public), trailingTrivia: .space)
        case .internal:
            DeclModifierSyntax(name: .keyword(.internal), trailingTrivia: .space)
        }
    }

}
