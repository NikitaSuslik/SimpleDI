enum RawDIModel {
    case component(RawComponent)
    case requester(RawRequester)
}

struct RawComponent {
    let isRoot: Bool
    let name: String
    let provides: [RawProvide]
    let children: [String]
}

struct RawRequester {
    let name: String
    let dependencies: [RawDependency]
}

struct RawProvide {
    let kind: Kind
    let dependency: RawDependency

    enum Kind {
        case just(expression: String)
        case injected(requesterName: String)
    }
}

struct RawDependency {
    let name: String
    let type: String
}
