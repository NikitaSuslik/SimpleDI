import Foundation
import SwiftSyntax

final class Generator {

    func generate(
        componentsForest: ComponentsForest,
        into outputFile: URL
    ) throws {
        let componentsExtensions = ComponentsExtensionsGenerator()
            .generateSyntax(componentsForest: componentsForest)

        let statements = CodeBlockItemListSyntax {
            componentsExtensions
        }

        let sourceFile = SourceFileSyntax(statements: statements)

        try Data(
            sourceFile.formatted().description.utf8
        ).write(to: outputFile)
    }

}
