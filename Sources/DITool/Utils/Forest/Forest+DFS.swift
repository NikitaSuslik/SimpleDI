//
//  File.swift
//  
//
//  Created by Nikita Nikonov on 31.03.2025.
//

typealias ForestDFS<V: ForestValue, E: ForestEdge> = Forest<V, E>.DFS where V.GraphKey == E.GraphKey

extension Forest {
    
    typealias DFS = InnerGraph.DFS
    
    var dfs: DFS {
        graph.dfs(startingKeys: roots)
    }
    
    func dfs(startingKeys: any Sequence<ForestKey>) -> DFS {
        graph.dfs(startingKeys: startingKeys)
    }

    func searchCycle() -> [InnerGraph.CyclePathPart]? {
        graph.searchCycle()
    }
}
