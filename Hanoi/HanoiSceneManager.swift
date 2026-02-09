import SceneKit

#if os(iOS)
import UIKit
typealias PlatformColor = UIColor
#elseif os(macOS)
import AppKit
typealias PlatformColor = NSColor
#endif

public struct Move {
    public let from: Int
    public let to: Int
    
    public init(from: Int, to: Int) {
        self.from = from
        self.to = to
    }
}

public class HanoiSceneManager {
    public let scene: SCNScene
    public let numberOfDisks: Int
    private var disks: [SCNNode] = []
    private let pegNodes: [SCNNode]
    
    // Dimensions as Float for positions, but we'll convert to CGFloat for geometry
    private var diskHeight: Float = 0.4
    private let diskMinRadius: CGFloat = 0.5
    private let diskMaxRadius: CGFloat = 2.0
    private let pegRadius: CGFloat = 0.1
    private let pegHeight: Float = 8.0
    private let pegSpacing: Float = 6.0
    private let basePlateHeight: Float = 0.5
    private let basePlateSize: Float = 20.0
    
    private func vec(_ x: Float, _ y: Float, _ z: Float) -> SCNVector3 {
        return SCNVector3(x, y, z)
    }
    
    public init(numberOfDisks: Int) {
        self.numberOfDisks = numberOfDisks
        self.scene = SCNScene()
        
        //proportional height!!
        self.diskHeight = min(0.4, (pegHeight - 0.4) / Float(numberOfDisks))
        
        // Create cool rods
        var pegs: [SCNNode] = []
        for i in 0..<3 {
            let peg = HanoiSceneManager.createPeg(radius: CGFloat(pegRadius), height: CGFloat(pegHeight))
            peg.position = SCNVector3(Float(i - 1) * pegSpacing, basePlateHeight + pegHeight * 0.5, 0)
            scene.rootNode.addChildNode(peg)
            pegs.append(peg)
        }
        pegNodes = pegs
        
        // Create base plate
        let basePlate = SCNBox(width: CGFloat(basePlateSize), height: CGFloat(basePlateHeight), length: CGFloat(basePlateSize), chamferRadius: 0.1)
        let baseNode = SCNNode(geometry: basePlate)
        baseNode.position = SCNVector3(0, 0, 0)
        baseNode.geometry?.firstMaterial?.diffuse.contents = PlatformColor.gray
        scene.rootNode.addChildNode(baseNode)
        
        // Create disks
        for i in 0..<numberOfDisks {
            let radiusRatio = Float(numberOfDisks - i - 1) / Float(numberOfDisks - 1)
            let radius = diskMinRadius + (diskMaxRadius - diskMinRadius) * CGFloat(radiusRatio)
            let disk = HanoiSceneManager.createDisk(radius: CGFloat(radius), height: CGFloat(diskHeight))
            let diskYOffset = (diskHeight * 0.5) + (diskHeight * Float(i))
            let diskY:Float = basePlateHeight + diskYOffset
            disk.position = SCNVector3(-pegSpacing, diskY, 0)
            disk.geometry?.firstMaterial?.diffuse.contents = PlatformColor(hue: CGFloat(i) / CGFloat(numberOfDisks), saturation: 0.8, brightness: 0.9, alpha: 1.0)
            scene.rootNode.addChildNode(disk)
            disks.append(disk)
        }
        
        // Add camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(0, 12, 20)
        cameraNode.look(at: SCNVector3(0, 5, 0))
        scene.rootNode.addChildNode(cameraNode)
        
        // Ambient light
        let ambientLight = SCNNode()
        ambientLight.light = SCNLight()
        ambientLight.light?.type = .ambient
        ambientLight.light?.color = PlatformColor(white: 0.3, alpha: 1.0)
        scene.rootNode.addChildNode(ambientLight)
        
        // Directional light
        let directionalLight = SCNNode()
        directionalLight.light = SCNLight()
        directionalLight.light?.type = .directional
        directionalLight.light?.color = PlatformColor(white: 0.8, alpha: 1.0)
        directionalLight.position = SCNVector3(0, 10, 10)
        directionalLight.look(at: SCNVector3(0, 0, 0))
        scene.rootNode.addChildNode(directionalLight)
    }
    
    private static func createPeg(radius: CGFloat, height: CGFloat) -> SCNNode {
        let cylinder = SCNCylinder(radius: radius, height: height)
        let node = SCNNode(geometry: cylinder)
        node.geometry?.firstMaterial?.diffuse.contents = PlatformColor.brown
        return node
    }
    
    private static func createDisk(radius: CGFloat, height: CGFloat) -> SCNNode {
        let cylinder = SCNCylinder(radius: radius, height: height)
        let node = SCNNode(geometry: cylinder)
        return node
    }
    
    private func animateMove(_ move: Move, duration: TimeInterval = 1.0, completion: (() -> Void)? = nil) {
        guard let disk = topDisk(at: move.from) else { return }
        
        let liftHeight: Float = 10.0
        let targetPeg = pegNodes[move.to]
        let targetPosition = targetTopPosition(at: move.to)
        
        // Animation sequence: lift, move horizontally, lower
        let liftAction = SCNAction.move(to: SCNVector3(x: Float(CGFloat(disk.position.x)), y: Float(CGFloat(liftHeight)), z: Float(CGFloat(disk.position.z))), duration: duration * 0.3)
        //move
        let moveHorizontal = SCNAction.move(to: SCNVector3(x: Float(CGFloat(targetPeg.position.x)), y: Float(CGFloat(liftHeight)), z: Float(CGFloat(targetPeg.position.z))), duration: duration * 0.4)
        //lower
        let lowerAction = SCNAction.move(to: SCNVector3(x: Float(CGFloat(targetPeg.position.x)), y: Float(CGFloat(targetPosition.y)), z: Float(CGFloat(targetPeg.position.z))), duration: duration * 0.3)
        
        liftAction.timingMode = .easeInEaseOut
        moveHorizontal.timingMode = .easeInEaseOut
        lowerAction.timingMode = .easeInEaseOut
        
        let sequence = SCNAction.sequence([liftAction, moveHorizontal, lowerAction])
        disk.runAction(sequence) {
            completion?()
        }
    }
    
    public func animateMoves(_ moves: [Move], delayBetweenMoves: TimeInterval = 0.5, moveDuration: TimeInterval = 1.0, completion: (() -> Void)? = nil) {
        guard !moves.isEmpty else { return }
        var remainingMoves = moves
        let move = remainingMoves.removeFirst()
        animateMove(move, duration: moveDuration) {
            DispatchQueue.main.asyncAfter(deadline: .now() + delayBetweenMoves) {
                self.animateMoves(remainingMoves, delayBetweenMoves: delayBetweenMoves, moveDuration: moveDuration)
            }
        }
        
        completion?()
    }
    
    public func animateMove(_ hanoiMove: HanoiMove, delayBetweenMoves: TimeInterval = 0.5, moveDuration: TimeInterval = 1.0, completion: (() -> Void)? = nil) {
        let move = Move(from: hanoiMove.fromRod, to: hanoiMove.toRod)
        animateMove(move, duration: moveDuration) {
            DispatchQueue.main.asyncAfter(deadline: .now() + delayBetweenMoves) {
                completion?()
            }
        }
    }

    private func topDisk(at pegIndex: Int) -> SCNNode? {
        let pegX = pegNodes[pegIndex].position.x
        return disks.filter { abs($0.position.x - pegX) < 0.01 }.max { $0.position.y < $1.position.y }
    }
    
    private func pegTopPosition(at pegIndex: Int, excluding excludedDisk: SCNNode? = nil) -> SCNVector3 {
        let peg = pegNodes[pegIndex]
        let disksOnPeg = disks.filter { abs(Float($0.position.x - peg.position.x)) < 0.01 && $0 != excludedDisk }
        let topY = disksOnPeg.map { (node: SCNNode) -> CGFloat in
            CGFloat(node.position.y)
        }.max() ?? CGFloat(basePlateHeight + diskHeight * 0.5)
       
        return SCNVector3(x: Float(CGFloat(peg.position.x)), y: Float(CGFloat(topY + CGFloat(diskHeight))), z: Float(CGFloat(peg.position.z)))
    }
    
    private func targetTopPosition(at pegIndex: Int) -> SCNVector3 {
        let peg = pegNodes[pegIndex]
        let disksOnPeg = disks.filter { abs($0.position.x - peg.position.x) < 0.01 }
        let topY = disksOnPeg.map { $0.position.y }.max() ?? Float(basePlateHeight + diskHeight * 0.5)
        return SCNVector3(x: Float(CGFloat(peg.position.x)), y: Float(CGFloat(topY + diskHeight)), z: Float(CGFloat(peg.position.z)))
    }
}
