# graph

Use this package when your data is a directed graph whose nodes are built once and then queried: dependency graphs, control-flow graphs, state machines, call graphs.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/graph", branch: "main")`
- `.product(name: "Graph", package: "graph")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Graph` (library)

## Traits

- `Algorithms`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Graph

- `Graph` (enum)
- `Graph.Adjacency` (enum)
- `Graph.Adjacency.Extract` (struct)
- `Graph.Adjacency.List` (struct)
- `Graph.Default` (enum)
- `Graph.Default.Value` (struct)
- `Graph.Distances` (struct)
- `Graph.Edge` (struct)
- `Graph.Edge.Error` (enum)
- `Graph.Forest` (struct)
- `Graph.Node` (typealias)
- `Graph.Remappable` (enum)
- `Graph.Remappable.Remap` (struct)
- `Graph.Sequential` (struct)
- `Graph.Sequential.Analyze` (struct)
- `Graph.Sequential.Builder` (struct)
- `Graph.Sequential.Builder.Error` (enum)
- `Graph.Sequential.Path` (struct)
- `Graph.Sequential.Reverse` (struct)
- `Graph.Sequential.Transform` (struct)
- `Graph.Sequential.Traverse` (struct)
- `Graph.Sequential.Traverse.First` (struct)
- `Graph.Traversal` (enum)
- `Graph.Traversal.First` (enum)
- `Graph.Traversal.First.Breadth` (struct)
- `Graph.Traversal.First.Breadth.Element` (typealias)
- `Graph.Traversal.First.Breadth.Failure` (typealias)
- `Graph.Traversal.First.Depth` (struct)
- `Graph.Traversal.First.Depth.Element` (typealias)
- `Graph.Traversal.First.Depth.Failure` (typealias)
- `Graph.Traversal.Topological` (struct)
- `Graph.Traversal.Topological.Element` (typealias)
