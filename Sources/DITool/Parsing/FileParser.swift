import SwiftSyntax
import SwiftParser
import Foundation


class FileParser {

    func parse(fileUrl: URL) throws -> [RawDIModel] {
        guard fileUrl.pathExtension == "swift" else { return [] }

        let source = try String(contentsOf: fileUrl, encoding: .utf8)
        let syntax = Parser.parse(source: source)

        return try syntax.statements.compactMap { codeBlockItem -> RawDIModel? in
            switch codeBlockItem.item {
            case let .decl(declSyntax):
                return try parseDeclSyntax(declSyntax: declSyntax)

            default:
                return nil
            }
        }
    }

}

private extension FileParser {
    func parseDeclSyntax(declSyntax: DeclSyntax) throws -> RawDIModel? {
        if let component = ComponentParser().parse(declSyntax: declSyntax) {
            return .component(component)
        } else if let requester = RequesterParser().parse(declSyntax: declSyntax) {
            return .requester(requester)
        } else {
            return nil
        }
    }
}
