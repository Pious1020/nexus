import SpriteKit
import SwiftUI

struct GraphSceneContainerView: View {
    let nodes: [GraphNode]
    let edges: [GraphEdge]
    let onNodeTap: (GraphNode) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scene = GraphScene(size: CGSize(width: 800, height: 800))

    var body: some View {
        GeometryReader { proxy in
            SpriteView(scene: scene, options: [.allowsTransparency])
                .background(Color.clear)
                .onAppear {
                    scene.size = proxy.size
                    scene.onNodeTapped = onNodeTap
                    scene.updateGraph(nodes: nodes, edges: edges, reduceMotion: reduceMotion)
                }
                .onChange(of: proxy.size) { _, newSize in
                    scene.size = newSize
                    scene.updateGraph(nodes: nodes, edges: edges, reduceMotion: reduceMotion)
                }
                .onChange(of: nodes) { _, _ in
                    scene.updateGraph(nodes: nodes, edges: edges, reduceMotion: reduceMotion)
                }
                .onChange(of: edges) { _, _ in
                    scene.updateGraph(nodes: nodes, edges: edges, reduceMotion: reduceMotion)
                }
                .onChange(of: reduceMotion) { _, value in
                    scene.updateGraph(nodes: nodes, edges: edges, reduceMotion: value)
                }
        }
    }
}
