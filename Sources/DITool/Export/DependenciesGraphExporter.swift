import Foundation

final class DependenciesGraphExporter {

    func export(_ graph: DependenciesGraph, output: URL) throws {
        try GraphExporter().exportWeightedGraph(graph, output: output)
    }

}

extension DependenciesGraphElement: TitlebleValue {

    var title: String {
        let provideStr: String = switch provide.kind {
        case .just(let expression):
            "'\(expression)'"
        case .injected(let requester):
            requester.name
        }
        return "\(provideStr) as \(provide.dependency.type) by \(component).\(provide.dependency.name)"
    }

}

extension Dependency: TitlebleEdge {

    var title: String { "(\(name): \(type))" }

}
