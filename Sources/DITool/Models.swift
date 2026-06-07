
struct Component {
    let isRoot: Bool
    let name: String
    let provides: [Provide]
    let deps: [Dependency]
}

extension Component: ForestValue {
    var key: String { name }
}

struct Requester {
    let name: String
    let dependencies: [Dependency]
}

struct Provide {
    let kind: Kind
    let dependency: Dependency

    enum Kind {
        case just(expression: String)
        case injected(requester: Requester)
    }
}

struct Dependency: Hashable {
    let name: String
    let type: String
}

struct DependenciesGraphElement {
    let provide: Provide
    let component: String
}

extension DependenciesGraphElement: GraphValue {
    var key: String { "\(component).\(provide.dependency.name)" }
}
