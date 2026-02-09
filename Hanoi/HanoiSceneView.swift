import SwiftUI
import SceneKit

#if os(iOS)
import UIKit

struct HanoiSceneView: UIViewRepresentable {
    let scene: SCNScene
    let pointOfView: SCNNode?
    let options: [SCNView.Option: Any]?
    
    init(scene: SCNScene, pointOfView: SCNNode? = nil, options: [SCNView.Option: Any]? = nil) {
        self.scene = scene
        self.pointOfView = pointOfView
        self.options = options
    }
    
    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        configureView(scnView)
        return scnView
    }
    
    func updateUIView(_ scnView: SCNView, context: Context) {
        configureView(scnView)
    }
    
    private func configureView(_ scnView: SCNView) {
        scnView.scene = scene
        scnView.pointOfView = pointOfView ?? scene.rootNode.childNode(withName: "camera", recursively: true)
        scnView.allowsCameraControl = true
        scnView.backgroundColor = UIColor.black
        if let options = options {
            for (key, value) in options {
                scnView.setValue(value, forKey: key.rawValue)
            }
        }
    }
}

#elseif os(macOS)
import AppKit

struct HanoiSceneView: NSViewRepresentable {
    let scene: SCNScene
    let pointOfView: SCNNode?
    let options: [SCNView.Option: Any]?
    
    init(scene: SCNScene, pointOfView: SCNNode? = nil, options: [SCNView.Option: Any]? = nil) {
        self.scene = scene
        self.pointOfView = pointOfView
        self.options = options
    }
    
    func makeNSView(context: Context) -> SCNView {
        let scnView = SCNView()
        configureView(scnView)
        return scnView
    }
    
    func updateNSView(_ scnView: SCNView, context: Context) {
        configureView(scnView)
    }
    
    private func configureView(_ scnView: SCNView) {
        scnView.scene = scene
        scnView.pointOfView = pointOfView ?? scene.rootNode.childNode(withName: "camera", recursively: true)
        scnView.allowsCameraControl = true
        scnView.backgroundColor = NSColor.black
        if let options = options {
            for (key, value) in options {
                scnView.setValue(value, forKey: key.rawValue)
            }
        }
    }
}
#endif