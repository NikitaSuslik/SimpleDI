//
//  File.swift
//  
//
//  Created by Nikita Nikonov on 06.09.2024.
//

import Foundation

protocol GraphValue {
    associatedtype GraphKey: Hashable
    var key: GraphKey { get }
}

protocol GraphEdge {
    associatedtype GraphKey: Hashable
    var neighbourKey: GraphKey { get }
}

typealias SimpleGraph<V: GraphValue> = Graph<V, SimpleGraphEdge<V.GraphKey>>
typealias WeightedGraph<V: GraphValue, W> = Graph<V, WeightedGraphEdge<V.GraphKey, W>>

struct Graph<V: GraphValue, E: GraphEdge> where V.GraphKey == E.GraphKey {
    typealias GraphKey = V.GraphKey
    typealias Value = V
    typealias Edge = E
    typealias Node = GraphNode<Value, Edge>
    
    var count: Int { nodes.count }
    
    private(set) var nodes: [GraphKey: Node]

    init() {
        nodes = [:]
    }

    init(nodes: [GraphKey: Node]) {
        self.nodes = nodes
    }

    @discardableResult
    mutating func getOrAddNode(_ value: V) -> Node {
        if let node = getNode(value) { return node }
        
        let key = value.key
        let node = Node(value: value)
        nodes[key] = node
        return node
    }
    
    func getNode(by key: GraphKey) -> Node? {
        return nodes[key]
    }
    
    func getNode(_ value: V) -> Node? {
        return getNode(by: value.key)
    }
    
    fileprivate mutating func addNode(_ node: Node) {
        nodes[node.key] = node
    }
}

extension Graph where E == SimpleGraphEdge<V.GraphKey> {
    mutating func addEdge(from parentValue: V, to childValue: V) {
        let parentNode = getOrAddNode(parentValue)
        let childNode = getOrAddNode(childValue)

        addEdge(from: parentNode, to: childNode)
    }
    
    private mutating func addEdge(from parentNode: Node, to childNode: Node) {
        let parentKey = parentNode.key
        let childKey = childNode.key
        
        if parentKey == childKey {
            childNode.addIncomingEdge(SimpleGraphEdge(neighbourKey: childKey))
            childNode.addOutgoingEdge(SimpleGraphEdge(neighbourKey: childKey))
        } else {
            parentNode.addOutgoingEdge(SimpleGraphEdge(neighbourKey: childKey))
            childNode.addIncomingEdge(SimpleGraphEdge(neighbourKey: parentKey))
        }
    }
}

extension Graph {
    mutating func addEdge<W>(from parentValue: V, to childValue: V, with weigh: W) where E == WeightedGraphEdge<V.GraphKey, W> {
        let parentNode = getOrAddNode(parentValue)
        let childNode = getOrAddNode(childValue)

        addEdge(from: parentNode, to: childNode, with: weigh)
    }
    
    private mutating func addEdge<W>(from parentNode: Node, to childNode: Node, with weight: W) where E == WeightedGraphEdge<V.GraphKey, W> {
        let parentKey = parentNode.key
        let childKey = childNode.key
        
        if parentKey == childKey {
            childNode.addIncomingEdge(WeightedGraphEdge(neighbourKey: childKey, weight: weight))
            childNode.addOutgoingEdge(WeightedGraphEdge(neighbourKey: childKey, weight: weight))
        } else {
            parentNode.addOutgoingEdge(WeightedGraphEdge(neighbourKey: childKey, weight: weight))
            childNode.addIncomingEdge(WeightedGraphEdge(neighbourKey: parentKey, weight: weight))
        }
    }
}

final class GraphNode<V: GraphValue, E: GraphEdge> {
    typealias GraphKey = V.GraphKey
    var key: GraphKey { value.key }
    let value: V
    fileprivate(set) var incomingEdges: [E]
    fileprivate(set) var outgoingEdges: [E]
    
    fileprivate init(value: V) {
        self.value = value
        self.incomingEdges = []
        self.outgoingEdges = []
    }
    
    init(value: V, incomingEdges: [E], outgoingEdges: [E]) {
        self.value = value
        self.incomingEdges = incomingEdges
        self.outgoingEdges = outgoingEdges
    }

    fileprivate func addOutgoingEdge(_ edge: E) {
        outgoingEdges.append(edge)
    }
    
    fileprivate func addOutgoingEdges(_ edges: [E]) {
        outgoingEdges.append(contentsOf: edges)
    }
    
    fileprivate func addIncomingEdge(_ edge: E) {
        incomingEdges.append(edge)
    }
    
    fileprivate func addIncomingEdges(_ edges: [E]) {
        incomingEdges.append(contentsOf: edges)
    }
}

struct SimpleGraphEdge<GraphKey: Hashable>: GraphEdge {
    let neighbourKey: GraphKey
}

struct WeightedGraphEdge<GraphKey: Hashable, W>: GraphEdge {
    let neighbourKey: GraphKey
    let weight: W
}
