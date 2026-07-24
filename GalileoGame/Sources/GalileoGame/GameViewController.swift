import AppKit
import SceneKit

class GameViewController: NSViewController, SCNSceneRendererDelegate {
    var scnView: SCNView!
    var gameScene: GameScene!
    
    var moveFwd = false
    var moveBwd = false
    var moveLeft = false
    var moveRight = false
    
    var yaw: Float = .pi
    var pitch: Float = 0
    
    override func loadView() {
        self.view = NSView()
        
        scnView = SCNView(frame: .zero)
        scnView.autoresizingMask = [.width, .height]
        scnView.allowsCameraControl = false
        scnView.showsStatistics = true
        scnView.backgroundColor = NSColor(calibratedRed: 143/255.0, green: 205/255.0, blue: 242/255.0, alpha: 1.0)
        scnView.delegate = self
        scnView.isPlaying = true
        
        self.view.addSubview(scnView)
        
        gameScene = GameScene()
        scnView.scene = gameScene
        
        let clickRecognizer = NSClickGestureRecognizer(target: self, action: #selector(handleClick(_:)))
        scnView.addGestureRecognizer(clickRecognizer)
    }
    
    override func viewDidLayout() {
        super.viewDidLayout()
        scnView.frame = view.bounds
    }
    
    override var acceptsFirstResponder: Bool {
        return true
    }
    
    @objc func handleClick(_ gesture: NSClickGestureRecognizer) {
        let p = gesture.location(in: scnView)
        let hitResults = scnView.hitTest(p, options: [:])
        
        for result in hitResults {
            var node: SCNNode? = result.node
            while let n = node {
                if let note = n.value(forKey: "studentNote") as? String {
                    let alert = NSAlert()
                    alert.messageText = "Student"
                    alert.informativeText = note
                    alert.addButton(withTitle: "OK")
                    alert.runModal()
                    return
                }
                node = n.parent
            }
        }
    }
    
    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 13, 126: moveFwd = true // W or Up
        case 1, 125: moveBwd = true // S or Down
        case 0, 123: moveLeft = true // A or Left
        case 2, 124: moveRight = true // D or Right
        default: super.keyDown(with: event)
        }
    }
    
    override func keyUp(with event: NSEvent) {
        switch event.keyCode {
        case 13, 126: moveFwd = false
        case 1, 125: moveBwd = false
        case 0, 123: moveLeft = false
        case 2, 124: moveRight = false
        default: super.keyUp(with: event)
        }
    }
    
    override func mouseDragged(with event: NSEvent) {
        let dx = Float(event.deltaX)
        let dy = Float(event.deltaY)
        
        yaw -= dx * 0.006
        pitch -= dy * 0.005
        pitch = max(-0.5, min(0.5, pitch))
    }
    
    func renderer(_ renderer: SCNSceneRenderer, updateAtTime time: TimeInterval) {
        let dt: Float = 1.0 / 60.0
        let speed: Float = 3.2
        
        if moveLeft { yaw += 1.6 * dt }
        if moveRight { yaw -= 1.6 * dt }
        
        let dirX = sin(yaw)
        let dirZ = cos(yaw)
        
        var s: Float = 0
        if moveFwd { s = -1 }
        else if moveBwd { s = 1 }
        
        let cameraNode = gameScene.cameraNode
        let pos = cameraNode.position
        
        if s != 0 {
            let nx = pos.x + dirX * speed * dt * s
            let nz = pos.z + dirZ * speed * dt * s
            
            if gameScene.isOpen(x: nx, z: pos.z) {
                cameraNode.position.x = max(-26, min(26, nx))
            }
            if gameScene.isOpen(x: pos.x, z: nz) {
                cameraNode.position.z = max(0.75, min(26, nz))
            }
        }
        
        cameraNode.eulerAngles = SCNVector3(pitch, yaw, 0)
        
        let t = Float(time)
        for (i, student) in gameScene.students.enumerated() {
            student.position.y = sin(t * 2.0 + Float(i)) * 0.02
        }
    }
}
