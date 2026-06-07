//
//  File.swift
//  
//
//  Created by Nikita Nikonov on 06.09.2024.
//

import Foundation

typealias ForestValue = GraphValue

typealias ForestEdge = GraphEdge

typealias SimpleForest<V: ForestValue> = Forest<V, SimpleGraphEdge<V.GraphKey>>
typealias WeightedForest<V: ForestValue, W> = Forest<V, WeightedGraphEdge<V.GraphKey, W>>

struct Forest<V: ForestValue, E: ForestEdge> where V.GraphKey == E.GraphKey {

    typealias Value = V
    typealias Edge = E
    typealias InnerGraph = Graph<V, E>
    typealias Node = InnerGraph.Node
    typealias ForestKey = V.GraphKey

    var count: Int { graph.count }
    var rootsNodes: [Node] { roots.map { getNode(by: $0)! } }
    
    private(set) var graph: InnerGraph
    private(set) var roots: Set<ForestKey>
    
    init() {
        self.graph = InnerGraph()
        self.roots = []
    }
    
    init(graph: InnerGraph, roots: Set<ForestKey>) {
        self.graph = graph
        self.roots = roots
    }
    
    @discardableResult
    mutating func getOrAddNode(_ value: V) -> Node {
        if let node = getNode(value) { return node }
        
        let key = value.key
        roots.insert(key)
        
        return graph.getOrAddNode(value)
    }
    
    func getNode(by key: ForestKey) -> Node? {
        return graph.getNode(by: key)
    }
    
    func getNode(_ value: V) -> Node? {
        return graph.getNode(value)
    }
    
    func isRoot(_ value: V) -> Bool {
        roots.contains(value.key)
    }
}

extension Forest where E == SimpleGraphEdge<V.GraphKey> {

    init(graph: InnerGraph) {
        self.graph = graph
        self.roots = Set(graph.nodes.values.compactMap { node -> V.GraphKey? in
            guard node.incomingEdges.isEmpty else { return nil }
            return node.key
        })
    }

    mutating func setChild(value childValue: V, to parentValue: V) {
        getOrAddNode(parentValue)
        getOrAddNode(childValue)

        let childKey = childValue.key
        roots.remove(childKey)

        graph.addEdge(from: childValue, to: parentValue)
    }

}

extension Forest {

    init<W>(graph: InnerGraph) where E == WeightedGraphEdge<V.GraphKey, W> {
        self.graph = graph
        self.roots = Set(graph.nodes.values.compactMap { node -> V.GraphKey? in
            guard node.incomingEdges.isEmpty else { return nil }
            return node.key
        })
    }

    mutating func setChild<W>(
        value childValue: V,
        to parentValue: V,
        with weight: W
    ) where E == WeightedGraphEdge<V.GraphKey, W> {
        getOrAddNode(parentValue)
        getOrAddNode(childValue)
        
        let childKey = childValue.key
        roots.remove(childKey)

        graph.addEdge(from: childValue, to: parentValue, with: weight)
    }

}
