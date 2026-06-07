
typealias ComponentsForest = SimpleForest<Component>

final class ComponentsForestBuilder {

    func build(models: [RawDIModel]) -> ComponentsForest {
        let componentsByName: [String : RawComponent] = componentsByName(models: models)
        let requestersByName: [String : RawRequester] = requestersByName(models: models)

        var componentsForest = ComponentsForest()

        for rawComponent in componentsByName.values {
            let provides = mapProvides(for: rawComponent, with: requestersByName)
            let deps = unavailableDependencies(provides: provides)
            let component = Component(
                isRoot: rawComponent.isRoot,
                name: rawComponent.name,
                provides: provides,
                deps: deps
            )
            componentsForest.getOrAddNode(component)
        }

        for rawComponent in componentsByName.values {
            let parent = componentsForest.getNode(by: rawComponent.name)!.value

            for child in rawComponent.children {
                let child = componentsForest.getNode(by: child)!.value

                componentsForest.setChild(value: child, to: parent)
            }
        }

        return componentsForest
    }

}


private extension ComponentsForestBuilder {

    func componentsByName(models: [RawDIModel]) -> [String: RawComponent] {
        var res = [String: RawComponent]()

        for model in models {
            guard case let .component(component) = model else { continue }
            res[component.name] = component
        }

        return res
    }

    func requestersByName(models: [RawDIModel]) -> [String: RawRequester] {
        var res = [String: RawRequester]()

        for model in models {
            guard case let .requester(requester) = model else { continue }
            res[requester.name] = requester
        }

        return res
    }

    func mapProvides(
        for component: RawComponent,
        with requestersByName: [String: RawRequester]
    ) -> [Provide] {
        return component.provides.map { rawProvide in
            let kind: Provide.Kind = switch rawProvide.kind {
            case let .just(expression):
                    .just(expression: expression)
            case let .injected(requesterName):
                    .injected(requester: Requester(raw: requestersByName[requesterName]!))
            }
            let dependency = Dependency(raw: rawProvide.dependency)
            return Provide(kind: kind, dependency: dependency)
        }
    }

    func unavailableDependencies(
        provides: [Provide]
    ) -> [Dependency] {
        let availableDependencies = Set(
            provides.map(\.dependency)
        )
        let requests = Set(
            provides.flatMap(\.dependencies)
        )
        return requests.subtracting(availableDependencies).sorted(by: { $0.name < $1.name })
    }

}

private extension Requester {

    init(raw: RawRequester) {
        self.init(name: raw.name, dependencies: raw.dependencies.map(Dependency.init(raw:)))
    }

}

private extension Dependency {

    init(raw: RawDependency) {
        self.init(name: raw.name, type: raw.type)
    }

}

private extension Provide {
    var dependencies: [Dependency] {
        switch kind {
        case .just: []
        case .injected(let requester): requester.dependencies
        }
    }
}
