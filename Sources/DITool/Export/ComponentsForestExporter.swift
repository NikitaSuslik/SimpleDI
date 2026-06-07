import Foundation

final class ComponentsForestExporter {

    func export(_ forest: ComponentsForest, output: URL) throws {
        try GraphExporter().exportSimpleGraph(forest.graph, output: output)
    }

}

extension Component: TitlebleValue {
    var title: String { name }
}
