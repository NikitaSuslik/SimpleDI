
extension Graph {
    typealias DFS = GraphDFS<V, E>
    typealias DFSWithStatus = GraphDFSWithStatus<V, E>

    var dfs: DFS {
        DFS(
            graph: self,
            keysQueue: Array(nodes.keys),
            isReversed: false
        )
    }

    func dfs(startingKeys: any Sequence<GraphKey>) -> DFS {
        DFS(
            graph: self,
            keysQueue: Array(startingKeys),
            isReversed: false
        )
    }
}

struct GraphDFS<V: GraphValue, E: GraphEdge>: Sequence where V.GraphKey == E.GraphKey {
    typealias InnerGraph = Graph<V, E>
    typealias GraphKey = InnerGraph.GraphKey
    typealias GraphNode = InnerGraph.Node

    typealias Iterator = GraphDFSIterator<V, E>

    fileprivate init(
        graph: InnerGraph,
        keysQueue: [GraphKey],
        isReversed: Bool
    ) {
        self.graph = graph
        self.keysQueue = keysQueue
        self.isReversed = isReversed
    }

    func reversed() -> GraphDFS {
        return GraphDFS(
            graph: graph,
            keysQueue: keysQueue,
            isReversed: !isReversed
        )
    }

    func withStatus() -> GraphDFSWithStatus<V, E> {
        GraphDFSWithStatus(
            graph: graph,
            keysQueue: keysQueue,
            isReversed: isReversed
        )
    }

    func withPath() -> GraphDFSWithPath<V, E> {
        GraphDFSWithPath(
            graph: graph,
            keysQueue: keysQueue,
            isReversed: isReversed
        )
    }

    func makeIterator() -> Iterator {
        return Iterator(
            graph: graph,
            keysQueue: keysQueue,
            isNextOutgoing: !isReversed
        )
    }
    
    private let graph: InnerGraph
    private let keysQueue: [GraphKey]
    private let isReversed: Bool
}

struct GraphDFSWithStatus<V: GraphValue, E: GraphEdge>: Sequence where V.GraphKey == E.GraphKey {
    typealias InnerGraph = Graph<V, E>
    typealias GraphKey = InnerGraph.GraphKey
    typealias GraphNode = InnerGraph.Node

    typealias WrappedIterator = GraphDFSIterator<V, E>
    typealias Status = WrappedIterator.Status
    typealias Iterator = IteratorWithStatus

    fileprivate init(
        graph: InnerGraph,
        keysQueue: [GraphKey],
        isReversed: Bool
    ) {
        self.graph = graph
        self.keysQueue = keysQueue
        self.isReversed = isReversed
    }

    func reversed() -> GraphDFSWithStatus {
        return GraphDFSWithStatus(
            graph: graph,
            keysQueue: keysQueue,
            isReversed: !isReversed
        )
    }

    func makeIterator() -> Iterator {
        let wrapped = WrappedIterator(
            graph: graph,
            keysQueue: keysQueue,
            isNextOutgoing: !isReversed
        )
        return IteratorWithStatus(wrapped: wrapped)
    }

    class IteratorWithStatus: IteratorProtocol {
        typealias Element = (WrappedIterator.Status, GraphNode)

        init(wrapped: WrappedIterator) {
            self.wrapped = wrapped
        }

        func skipCurrent() {
            wrapped.skipCurrent()
        }

        func next() -> Element? {
            guard let next = wrapped.next() else { return nil }
            return (wrapped.status, next)
        }

        private let wrapped: WrappedIterator
    }

    private let graph: InnerGraph
    private let keysQueue: [GraphKey]
    private let isReversed: Bool
}

struct GraphDFSWithPath<V: GraphValue, E: GraphEdge>: Sequence where V.GraphKey == E.GraphKey {
    typealias InnerGraph = Graph<V, E>
    typealias GraphKey = InnerGraph.GraphKey
    typealias GraphNode = InnerGraph.Node

    typealias WrappedIterator = GraphDFSIterator<V, E>
    typealias Path = [V]
    typealias Iterator = IteratorWithPath

    fileprivate init(
        graph: InnerGraph,
        keysQueue: [GraphKey],
        isReversed: Bool
    ) {
        self.graph = graph
        self.keysQueue = keysQueue
        self.isReversed = isReversed
    }

    func reversed() -> GraphDFSWithPath {
        return GraphDFSWithPath(
            graph: graph,
            keysQueue: keysQueue,
            isReversed: !isReversed
        )
    }

    func makeIterator() -> Iterator {
        let wrapped = WrappedIterator(
            graph: graph,
            keysQueue: keysQueue,
            isNextOutgoing: !isReversed
        )
        return IteratorWithPath(wrapped: wrapped, graph: graph)
    }

    class IteratorWithPath: IteratorProtocol {
        typealias Element = (Path, GraphNode)

        init(wrapped: WrappedIterator, graph: InnerGraph) {
            self.wrapped = wrapped
            self.graph = graph
        }

        func skipCurrent() {
            wrapped.skipCurrent()
        }

        func next() -> Element? {
            guard let next = wrapped.next() else { return nil }
            let path: [V] = wrapped.status.stack.map { graph.getNode(by: $0.0)!.value }
            return (path, next)
        }

        private let wrapped: WrappedIterator
        private let graph: InnerGraph
    }

    private let graph: InnerGraph
    private let keysQueue: [GraphKey]
    private let isReversed: Bool
}

// MARK: - Graph DFS iterator

final class GraphDFSIterator<
    V: GraphValue,
    E: GraphEdge
>: IteratorProtocol where V.GraphKey == E.GraphKey {
    typealias InnerGraph = Graph<V, E>
    typealias GraphKey = InnerGraph.GraphKey
    typealias GraphNode = InnerGraph.Node


    typealias Element = GraphNode

    struct Status {
        typealias StackElement = (GraphKey, E?)
        typealias Stack = [StackElement]

        private enum NodeStatus {
            case inProcess, done
        }

        private(set) var stack: Stack  = []

        var isStackEmpty: Bool { stack.isEmpty }
        var depth: Int { stack.count - 1 }
        var stackTop: StackElement? { stack.last }

        fileprivate mutating func pushToStack(_ element: StackElement) {
            stack.append(element)
        }

        fileprivate mutating func popFromStack() -> StackElement? {
            stack.popLast()
        }

        func indexInStack(of node: GraphNode) -> Stack.Index? {
            indexInStack(by: node.key)
        }

        func indexInStack(by nodeKey: GraphKey) -> Stack.Index? {
            stack.firstIndex(where: { $0.0 == nodeKey })
        }

        func isVisited(of node: GraphNode) -> Bool {
            isVisited(by: node.key)
        }

        func isVisited(by nodeKey: GraphKey) -> Bool {
            statuses[nodeKey] != nil
        }

        func isOnProcess(of node: GraphNode) -> Bool {
            isOnProcess(by: node.key)
        }

        func isOnProcess(by nodeKey: GraphKey) -> Bool {
            statuses[nodeKey] == .inProcess
        }

        func isDone(of node: GraphNode) -> Bool {
            isDone(by: node.key)
        }

        func isDone(by nodeKey: GraphKey) -> Bool {
            statuses[nodeKey] == .done
        }

        fileprivate mutating func onProcess(_ node: GraphNode) {
            onProcess(by: node.key)
        }

        fileprivate mutating func onProcess(by nodeKey: GraphKey) {
            statuses[nodeKey] = .inProcess
        }

        fileprivate mutating func onDone(_ node: GraphNode) {
            onDone(by: node.key)
        }

        fileprivate mutating func onDone(by nodeKey: GraphKey) {
            statuses[nodeKey] = .done
        }

        private var statuses: [GraphKey: NodeStatus] = [:]
    }

    private(set) var status: Status = Status()

    fileprivate init(
        graph: InnerGraph,
        keysQueue: [GraphKey],
        isNextOutgoing: Bool
    ) {
        self.graph = graph
        self.allKeysStack = keysQueue.reversed()
        self.isNextOutgoing = isNextOutgoing
    }

    func skipCurrent() {
        guard let keyForSkip = status.popFromStack()?.0 else { return }
        status.onDone(by: keyForSkip)
    }

    func next() -> Element? {
        while let key = nextKey()?.0 {
            let node = graph.getNode(by: key)!

            if !status.isVisited(by: key) {
                status.onProcess(node)
                return node
            }

            var haveNext = false
            for edgeToNext in nextEdges(for: node) {
                guard !status.isVisited(by: edgeToNext.neighbourKey) else { continue }
                haveNext = true
                status.pushToStack((edgeToNext.neighbourKey, edgeToNext))
                break
            }

            if haveNext { continue }
            if let poppedKey = status.popFromStack()?.0 {
                status.onDone(by: poppedKey)
            }
        }
        return nil
    }

    private func nextEdges(for node: GraphNode) -> [E] {
        isNextOutgoing ? node.outgoingEdges : node.incomingEdges
    }

    private func nextKey() -> (GraphKey, E?)? {
        if status.isStackEmpty {
            guard let nextKey = nextInitialKey() else { return nil }
            status.pushToStack((nextKey, nil))
        }
        return status.stackTop
    }

    private func nextInitialKey() -> GraphKey? {
        while let nextKey = allKeysStack.popLast() {
            if !status.isVisited(by: nextKey) { return nextKey }
        }
        return nil
    }

    private var allKeysStack: [GraphKey]
    private let graph: InnerGraph
    private let isNextOutgoing: Bool
}

extension Graph {

    struct CyclePathPart {
        let node: Node
        let edge: E
    
        var value: V { node.value }
    }
    
    func searchCycle(startingKeys: (any Sequence<Graph<V, E>.GraphKey>)? = nil) -> [CyclePathPart]? {
        let dfs = if let startingKeys {
            dfs(startingKeys: startingKeys)
        } else {
            dfs
        }

        for (status, node) in dfs.withStatus() {
            for edgeToChild in node.outgoingEdges {
                guard status.isOnProcess(by: edgeToChild.neighbourKey) else { continue }
                return getCyclePath(
                    status,
                    cycledEdge: edgeToChild
                )
            }
        }
        return nil
    }
    
    private func getCyclePath(
        _ status: GraphDFSWithStatus<V, E>.Status,
        cycledEdge: E
    ) -> [CyclePathPart] {
        let positionInStack = status.indexInStack(by: cycledEdge.neighbourKey)!
        return status.stack[positionInStack...].map { stackElement in
            CyclePathPart(
                node: getNode(by: stackElement.0)!,
                edge: stackElement.1 ?? cycledEdge
            )
        }
    }

}
