import Foundation

protocol TitlebleValue: GraphValue {
    var title: String { get }
}

protocol TitlebleEdge {
    var title: String { get }
}

final class GraphExporter {

    func exportSimpleGraph<V: TitlebleValue>(
        _ graph: SimpleGraph<V>,
        output: URL
    ) throws {
        var res: [String] = ["digraph {"]

        for node in graph.dfs {
            for outgoingEdge in node.outgoingEdges {
                let destinationNode = graph.getNode(by: outgoingEdge.neighbourKey)!
                res.append("\"\(node.value.title)\" -> \"\(destinationNode.value.title)\"")
            }
        }

        res.append("}")

        let data = res.joined(separator: "\n").data(using: .utf8)!
        try data.write(to: output)
    }

    func exportWeightedGraph<V: TitlebleValue, E: TitlebleEdge>(
        _ graph: WeightedGraph<V, E>,
        output: URL
    ) throws {
        var res: [String] = ["digraph {"]

        for node in graph.dfs {
            for outgoingEdge in node.outgoingEdges {
                let destinationNode = graph.getNode(by: outgoingEdge.neighbourKey)!
                var str = "\"\(node.value.title)\" -> \"\(destinationNode.value.title)\""
                str += " [label=\"\(outgoingEdge.weight.title)\"];"
                res.append(str)
            }
        }

        res.append("}")

        let data = res.joined(separator: "\n").data(using: .utf8)!
        try data.write(to: output)
    }

}
