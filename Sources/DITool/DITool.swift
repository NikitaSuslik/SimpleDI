import ArgumentParser
import Foundation

@main
struct DITool: AsyncParsableCommand {

    @Option(parsing: .upToNextOption)
    var inputFiles: [String]

    @Option
    var outputDir: String

    func run() throws {
        let models = try parseModels()

        printProvideInfo(models: models)

        let componentsForest = ComponentsForestBuilder()
            .build(models: models)

        let dependenciesGraph = DependenciesGraphBuilder()
            .build(componentsForest: componentsForest)

        // try validateDependenciesGraph(dependenciesGraph: dependenciesGraph)

        try generate(componentsForest: componentsForest)
    }

}

private extension DITool {

    var outputDirUrl: URL {
        URL(filePath: outputDir).absoluteURL.standardized
    }

    func parseModels() throws -> [RawDIModel] {
        let input: [URL] = inputFiles.map {
            URL(filePath: $0).absoluteURL.standardized
        }

        return try input.flatMap {
            try FileParser().parse(fileUrl: $0)
        }
    }

    func exportComponentsForest(componentsForest: ComponentsForest) throws {
        let output = URL(filePath: outputDir)
            .absoluteURL
            .standardized
            .appending(components: "components.dot")
        try ComponentsForestExporter()
            .export(
                componentsForest,
                output: output
            )
    }

    func exportDependenciesGraphToGraphviz(dependenciesGraph: DependenciesGraph) throws {
        let output = URL(filePath: outputDir)
            .absoluteURL
            .standardized
            .appending(components: "dependencies.dot")
        try DependenciesGraphExporter().export(dependenciesGraph, output: output)
    }

    func generate(
        componentsForest: ComponentsForest
    ) throws {
        let output = URL(filePath: outputDir)
            .absoluteURL
            .standardized
            .appending(components: "generated.swift")

        try Generator().generate(
            componentsForest: componentsForest,
            into: output
        )
    }

}

func printProvideInfo(models: [RawDIModel]) {
    var justCount = 0
    var injectedCount = 0

    for model in models {
        guard case let .component(component) = model else { continue }
        for provide in component.provides {
            switch provide.kind {
            case .just: justCount += 1
            case .injected: injectedCount += 1
            }
        }
    }

    print("Just count:", justCount)
    print("Injected count:", injectedCount)
}
