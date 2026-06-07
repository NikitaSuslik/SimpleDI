import Foundation
import SwiftSyntax
import SwiftSyntaxBuilder

enum ProjectSize: String {
    case xlight, light, medium, hight, xhight
}

enum ProjectType: String {
    case macro, notmacro
}

final class Generator {

    func generate(size: ProjectSize, type: ProjectType, in outDir: URL) {
        let filesCount = size.filesCount
        for fileNumber in 0..<filesCount {
            let fileName = "TestFile\(fileNumber)"
            let fileOut = outDir
                .appending(path: fileName)
                .appendingPathExtension("swift")

            let sourceSyntax = SourceFileSyntax {
                for subNum in 0..<3 {
                     ClassGenerator()
                        .generate(type: type, name: "TestClass\(fileNumber)_\(subNum)")

                }
            }

            let source = sourceSyntax.description
            try! Data(source.utf8).write(to: fileOut)
        }
    }

}

private final class ClassGenerator {

    func generate(type: ProjectType, name: String) -> ClassDeclSyntax {
        return switch type {
        case .macro:
            DeclSyntax(stringLiteral:
                """
                @AutoInit
                final class \(name) {
                \((0..<10).map({ "    let prop\($0): Int" }).joined(separator: "\n"))
                }
                """
            ).cast(ClassDeclSyntax.self)

        case .notmacro:
            DeclSyntax(stringLiteral:
                """
                final class \(name) {
                \((0..<10).map({ "    let prop\($0): Int" }).joined(separator: "\n"))
                
                    init(\((0..<10).enumerated().map({ "prop\($1): Int" }).joined(separator: ", "))) {
                    \((0..<10).map({ "    self.prop\($0) = \($0)" }).joined(separator: "\n"))
                    }
                }
                """
            ).cast(ClassDeclSyntax.self)
        }
    }

}

private extension ProjectSize {
    var filesCount: Int {
        switch self {
        case .xlight: 50
        case .light: 128
        case .medium: 512
        case .hight: 2048
        case .xhight: 8192
        }
    }
}
