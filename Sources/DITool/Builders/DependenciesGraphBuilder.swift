
typealias DependenciesGraph = WeightedGraph<DependenciesGraphElement, Dependency>

final class DependenciesGraphBuilder {

    typealias AvailableDependencies = [String: DependenciesGraphElement]

    func build(componentsForest: ComponentsForest) -> DependenciesGraph {
        var dependenciesGraph = DependenciesGraph()
        var availableDependenciesByComponent: [ComponentsForest.ForestKey: AvailableDependencies] = [:]

        for (path, node) in componentsForest.dfs.reversed().withPath() {
            let component = node.value

            var elementsOfCurrentComponent: [DependenciesGraphElement] = []
            var availableDependencies: AvailableDependencies = [:]

            if let parentKey = path.parentKey {
                availableDependencies = availableDependenciesByComponent[parentKey]!
            }

            for provide in component.provides {
                let element = DependenciesGraphElement(
                    provide: provide,
                    component: component.name
                )
                elementsOfCurrentComponent.append(element)
                availableDependencies[provide.dependency.name] = element
                dependenciesGraph.getOrAddNode(element)
            }

            availableDependenciesByComponent[node.key] = availableDependencies

            for element in elementsOfCurrentComponent {
                guard case let .injected(requester) = element.provide.kind
                else { continue }

                for dependency in requester.dependencies {
                    guard let resolvedDependency = availableDependencies[dependency.name]
                    else { fatalError("Unresolved dependency!") }

                    dependenciesGraph.addEdge(
                        from: element,
                        to: resolvedDependency,
                        with: dependency
                    )
                }
            }
        }

        return dependenciesGraph
    }

}

extension GraphDFSWithPath<ComponentsForest.Value, ComponentsForest.Edge>.Path {

    var parentKey: ComponentsForest.ForestKey? {
        if count > 1 {
            return self[count - 2].key
        } else {
            return nil
        }
    }

}
