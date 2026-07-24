import SceneKit
import CoreGraphics
import AppKit

class GameScene: SCNScene {
    let cameraNode = SCNNode()
    var students: [SCNNode] = []
    
    override init() {
        super.init()
        setupScene()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupScene() {
        self.background.contents = NSColor(calibratedRed: 143/255.0, green: 205/255.0, blue: 242/255.0, alpha: 1.0)
        self.fogColor = NSColor(calibratedRed: 143/255.0, green: 205/255.0, blue: 242/255.0, alpha: 1.0)
        self.fogStartDistance = 18
        self.fogEndDistance = 70
        
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 62
        cameraNode.position = SCNVector3(0, 1.65, 20)
        self.rootNode.addChildNode(cameraNode)
        
        let ambient = SCNLight()
        ambient.type = .ambient
        ambient.color = NSColor(calibratedWhite: 0.8, alpha: 1.0)
        let ambientNode = SCNNode()
        ambientNode.light = ambient
        self.rootNode.addChildNode(ambientNode)
        
        let sun = SCNLight()
        sun.type = .directional
        sun.color = NSColor(calibratedRed: 1.0, green: 0.95, blue: 0.8, alpha: 1.0)
        let sunNode = SCNNode()
        sunNode.light = sun
        sunNode.position = SCNVector3(-15, 20, 10)
        sunNode.look(at: SCNVector3(0, 0, 0))
        self.rootNode.addChildNode(sunNode)
        
        buildGeometry()
    }
    
    func box(w: CGFloat, h: CGFloat, d: CGFloat, x: Float, y: Float, z: Float, color: NSColor, rotY: Float = 0) {
        let geo = SCNBox(width: w, height: h, length: d, chamferRadius: 0)
        let mat = SCNMaterial()
        mat.diffuse.contents = color
        mat.lightingModel = .constant
        geo.materials = [mat]
        let node = SCNNode(geometry: geo)
        node.position = SCNVector3(x, y, z)
        node.eulerAngles.y = rotY
        self.rootNode.addChildNode(node)
    }
    
    func buildGeometry() {
        let brickColor = NSColor(calibratedRed: 0.89, green: 0.88, blue: 0.84, alpha: 1.0)
        let panelColor = NSColor(calibratedRed: 0.13, green: 0.12, blue: 0.1, alpha: 1.0)
        let glassColor = NSColor(calibratedRed: 0.17, green: 0.22, blue: 0.26, alpha: 1.0)
        let roadColor = NSColor.gray
        
        // Ground
        let groundGeo = SCNPlane(width: 90, height: 90)
        let gMat = SCNMaterial()
        gMat.diffuse.contents = roadColor
        groundGeo.materials = [gMat]
        let groundNode = SCNNode(geometry: groundGeo)
        groundNode.eulerAngles.x = -.pi/2
        groundNode.position.z = 8
        self.rootNode.addChildNode(groundNode)
        
        // Building blocks (rough approximations)
        box(w: 13, h: 7, d: 7, x: -7, y: 3.5, z: -3.5, color: brickColor)
        box(w: 14, h: 1.1, d: 8, x: -7, y: 7.55, z: -3.5, color: brickColor)
        box(w: 5, h: 6, d: 0.3, x: -6.5, y: 3, z: 0.55, color: panelColor)
        box(w: 3.2, h: 4.3, d: 0.25, x: -2.3, y: 2.15, z: 0.55, color: glassColor)
        
        box(w: 9, h: 5.5, d: 7, x: 2, y: 2.75, z: -3, color: brickColor)
        box(w: 4, h: 0.6, d: 0.3, x: 0.5, y: 4.4, z: 0.52, color: NSColor.darkGray)
        
        createStudent(x: -6, z: 2.6, color: .red, note: "Un grupo esperando en la puerta antes de entrar.")
        createStudent(x: -2.3, z: 1.1, color: .blue, note: "Alguien contando algo con las manos, como siempre.")
        createStudent(x: 4, z: 2.4, color: .yellow, note: "Con la mochila casi arrastrando por el suelo.")
    }
    
    func createStudent(x: Float, z: Float, color: NSColor, note: String) {
        let parent = SCNNode()
        parent.position = SCNVector3(x, 0, z)
        parent.setValue(note, forKey: "studentNote")
        
        let bodyGeo = SCNCylinder(radius: 0.24, height: 0.75)
        bodyGeo.radialSegmentCount = 6
        let bodyNode = SCNNode(geometry: bodyGeo)
        bodyNode.position.y = 0.55
        bodyNode.geometry?.firstMaterial?.diffuse.contents = color
        parent.addChildNode(bodyNode)
        
        let headGeo = SCNSphere(radius: 0.16)
        headGeo.segmentCount = 6
        let headNode = SCNNode(geometry: headGeo)
        headNode.position.y = 1.05
        headNode.geometry?.firstMaterial?.diffuse.contents = NSColor.orange
        parent.addChildNode(headNode)
        
        self.rootNode.addChildNode(parent)
        students.append(parent)
    }
    
    func isOpen(x: Float, z: Float) -> Bool {
        let r: Float = 0.4
        let colliders: [(minX: Float, maxX: Float, minZ: Float, maxZ: Float)] = [
            (-13.5, 6.5, -7, 0.68),
            (-13.5, -3.3, 1.7, 2.0),
            (-1.3, 6.5, 1.7, 2.0)
        ]
        
        for b in colliders {
            if x + r > b.minX && x - r < b.maxX && z + r > b.minZ && z - r < b.maxZ {
                return false
            }
        }
        return true
    }
}
