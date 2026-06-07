//
//import SwiftSyntax
//import SwiftSyntaxBuilder
//
//func greting() {
//    print("Hello, SwiftSyntax!")
//}
//
//FunctionDeclSyntax(
//    name: .identifier("greting"),
//    signature: FunctionSignatureSyntax(
//        parameterClause: FunctionParameterClauseSyntax(
//            parameters: []
//        )
//    ),
//    body: CodeBlockSyntax(
//        statements: CodeBlockItemListSyntax {
//            FunctionCallExprSyntax(
//                calledExpression: DeclReferenceExprSyntax(baseName: .identifier("print")),
//                leftParen: .leftParenToken(),
//                arguments: LabeledExprListSyntax {
//                    LabeledExprSyntax(
//                        expression: StringLiteralExprSyntax(content: "Hello, SwiftSyntax!")
//                    )
//                },
//                rightParen: .rightParenToken()
//            )
//        }
//    )
//)

// MyComponent.swift

class Preson {
    let name: String
    let secondName: String

    internal init(name: String, secondName: String) {
        self.name = name
        self.secondName = secondName
    }
}
