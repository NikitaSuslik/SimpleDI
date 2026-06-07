import ArgumentParser
import Foundation

@main
struct MeasureGenerator: AsyncParsableCommand {

    @Option
    var projectSize: ProjectSize

    @Option
    var projectType: ProjectType

    @Option
    var output: String

    func run() throws {
        Generator()
            .generate(
                size: projectSize,
                type: projectType,
                in: URL(filePath: output, directoryHint: .isDirectory)
            )
    }
}

extension ProjectSize: ExpressibleByArgument { }
extension ProjectType: ExpressibleByArgument { }
