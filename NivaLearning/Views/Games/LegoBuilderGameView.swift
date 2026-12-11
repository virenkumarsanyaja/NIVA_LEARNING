import SceneKit
import SwiftUI

private enum BrickColorOption: String, CaseIterable, Identifiable {
    case red = "Red"
    case blue = "Blue"
    case yellow = "Yellow"
    case green = "Green"
    case orange = "Orange"
    case purple = "Purple"

    var id: String { rawValue }

    var uiColor: UIColor {
        switch self {
        case .red: return .systemRed
        case .blue: return .systemBlue
        case .yellow: return .systemYellow
        case .green: return .systemGreen
        case .orange: return .systemOrange
        case .purple: return .systemPurple
        }
    }

    var swiftUIColor: Color {
        Color(uiColor)
    }
}

private enum BrickSizeOption: String, CaseIterable, Identifiable {
    case oneByOne = "1×1"
    case twoByOne = "2×1"
    case twoByTwo = "2×2"

    var id: String { rawValue }

    var widthUnits: Int {
        switch self {
        case .oneByOne: return 1
        case .twoByOne, .twoByTwo: return 2
        }
    }

    var depthUnits: Int {
        switch self {
        case .oneByOne, .twoByOne: return 1
        case .twoByTwo: return 2
        }
    }
}

private enum BuildChallenge: String, CaseIterable, Identifiable {
    case freeBuild = "Free Build"
    case tower = "Tall Tower (6+ bricks)"
    case pyramid = "3D Stairs (6+ bricks)"
    case bridge = "Mini Bridge (5+ bricks)"

    var id: String { rawValue }

    var goalCount: Int {
        switch self {
        case .freeBuild: return 5
        case .tower: return 6
        case .pyramid: return 6
        case .bridge: return 5
        }
    }

    var hint: String {
        switch self {
        case .freeBuild: return "Tap the green baseplate or top of any brick to snap 3D bricks! Drag to rotate."
        case .tower: return "Stack 6 bricks high by tapping on top of each brick!"
        case .pyramid: return "Build 3D steps side-by-side and stack higher!"
        case .bridge: return "Place two pillars and connect them across the top!"
        }
    }
}

private struct PlacedBrick: Identifiable {
    let id = UUID()
    let gridX: Int
    let gridY: Int
    let gridZ: Int
    let width: Int
    let depth: Int
    let color: UIColor
}

struct LegoBuilderGameView: View {
    @Environment(ProgressStore.self) private var progressStore
    @Environment(\.dismiss) private var dismiss

    @State private var selectedColor: BrickColorOption = .red
    @State private var selectedSize: BrickSizeOption = .twoByOne
    @State private var selectedChallenge: BuildChallenge = .tower
    @State private var bricks: [PlacedBrick] = []
    @State private var isFinished = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            VStack(spacing: 12) {
                // Challenge picker & progress
                HStack {
                    Picker("Mode", selection: $selectedChallenge) {
                        ForEach(BuildChallenge.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.menu)

                    Spacer()

                    Text("Bricks: \(bricks.count)/\(selectedChallenge.goalCount)")
                        .font(.subheadline.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .glassEffect(.regular.tint(.blue), in: .capsule)
                }
                .padding(.horizontal)

                Text(selectedChallenge.hint)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                // 3D SceneKit LEGO Viewport
                LegoSceneViewRepresentable(
                    bricks: bricks,
                    onTapLocation: { gx, gy, gz in
                        addBrick(atX: gx, y: gy, z: gz)
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
                )
                .padding(.horizontal)

                // Brick Size + Color Palette
                VStack(spacing: 10) {
                    HStack(spacing: 10) {
                        ForEach(BrickSizeOption.allCases) { size in
                            Button {
                                selectedSize = size
                                HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
                            } label: {
                                Text(size.rawValue)
                                    .font(.subheadline.bold())
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .foregroundStyle(selectedSize == size ? .white : .primary)
                                    .glassEffect(
                                        selectedSize == size ? .regular.tint(.blue).interactive() : .regular.interactive(),
                                        in: .capsule
                                    )
                            }
                            .buttonStyle(.plain)
                        }

                        Spacer()

                        Button {
                            if !bricks.isEmpty {
                                bricks.removeLast()
                                HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
                            }
                        } label: {
                            Image(systemName: "arrow.uturn.backward")
                        }
                        .buttonStyle(.glass)
                        .disabled(bricks.isEmpty)

                        Button {
                            bricks.removeAll()
                        } label: {
                            Image(systemName: "trash")
                        }
                        .buttonStyle(.glass)
                        .disabled(bricks.isEmpty)
                    }

                    HStack(spacing: 12) {
                        ForEach(BrickColorOption.allCases) { option in
                            Button {
                                selectedColor = option
                                HapticsManager.impact(.light, enabled: progressStore.profile.hapticsEnabled)
                            } label: {
                                Circle()
                                    .fill(option.swiftUIColor)
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.primary, lineWidth: selectedColor == option ? 3 : 0)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button {
                        completeBuild()
                    } label: {
                        Text("Finish 3D Build")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 6)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.green)
                    .disabled(bricks.isEmpty)
                }
                .padding(.horizontal)
                .padding(.bottom, 8)
            }
            .padding(.top, 8)

            if isFinished {
                Color.black.opacity(0.35).ignoresSafeArea()
                let stars = bricks.count >= selectedChallenge.goalCount ? 3 : 2
                CelebrationOverlay(
                    title: "3D Master Builder!",
                    subtitle: "You built an awesome 3D creation with \(bricks.count) bricks!",
                    starsEarned: stars,
                    primaryButtonTitle: "Build Another",
                    onPrimary: {
                        bricks.removeAll()
                        isFinished = false
                    },
                    onSecondary: { dismiss() }
                )
            }
        }
        .navigationTitle("3D Brick Builder")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func addBrick(atX gx: Int, y gy: Int, z gz: Int) {
        let clampedX = max(-4, min(4, gx))
        let clampedZ = max(-4, min(4, gz))
        let newBrick = PlacedBrick(
            gridX: clampedX,
            gridY: max(0, gy),
            gridZ: clampedZ,
            width: selectedSize.widthUnits,
            depth: selectedSize.depthUnits,
            color: selectedColor.uiColor
        )
        bricks.append(newBrick)
        HapticsManager.impact(.medium, enabled: progressStore.profile.hapticsEnabled)
    }

    private func completeBuild() {
        let stars = bricks.count >= selectedChallenge.goalCount ? 3 : 2
        progressStore.recordSession(
            category: .funGames,
            correct: min(bricks.count, selectedChallenge.goalCount),
            total: selectedChallenge.goalCount,
            starsEarned: stars
        )
        HapticsManager.notify(.success, enabled: progressStore.profile.hapticsEnabled)
        isFinished = true
    }
}

private struct LegoSceneViewRepresentable: UIViewRepresentable {
    let bricks: [PlacedBrick]
    let onTapLocation: (Int, Int, Int) -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(onTapLocation: onTapLocation)
    }

    func makeUIView(context: Context) -> SCNView {
        let sceneView = SCNView()
        sceneView.backgroundColor = UIColor.systemGroupedBackground
        sceneView.allowsCameraControl = true
        sceneView.autoenablesDefaultLighting = true

        let scene = SCNScene()
        sceneView.scene = scene

        // Camera
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.position = SCNVector3(x: 6, y: 7, z: 9)
        cameraNode.look(at: SCNVector3(0, 0.5, 0))
        scene.rootNode.addChildNode(cameraNode)

        // Baseplate (10x10 LEGO green plate)
        let baseGeometry = SCNBox(width: 10, height: 0.3, length: 10, chamferRadius: 0.05)
        baseGeometry.firstMaterial?.diffuse.contents = UIColor.systemGreen.withAlphaComponent(0.85)
        let baseNode = SCNNode(geometry: baseGeometry)
        baseNode.name = "baseplate"
        baseNode.position = SCNVector3(0, -0.15, 0)
        scene.rootNode.addChildNode(baseNode)

        // Add subtle studs on baseplate
        for x in -4...4 {
            for z in -4...4 {
                let stud = SCNCylinder(radius: 0.22, height: 0.12)
                stud.firstMaterial?.diffuse.contents = UIColor.systemGreen
                let studNode = SCNNode(geometry: stud)
                studNode.name = "baseplate"
                studNode.position = SCNVector3(Float(x), 0.06, Float(z))
                scene.rootNode.addChildNode(studNode)
            }
        }

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        sceneView.addGestureRecognizer(tap)
        context.coordinator.sceneView = sceneView

        return sceneView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        context.coordinator.onTapLocation = onTapLocation
        guard let root = uiView.scene?.rootNode else { return }

        // Remove previously rendered dynamic bricks and re-sync
        root.childNodes.filter { $0.name == "placedBrick" }.forEach { $0.removeFromParentNode() }

        for brick in bricks {
            let brickNode = makeBrickNode(brick)
            root.addChildNode(brickNode)
        }
    }

    private func makeBrickNode(_ brick: PlacedBrick) -> SCNNode {
        let unit: CGFloat = 1.0
        let height: CGFloat = 0.75
        let box = SCNBox(
            width: CGFloat(brick.width) * unit - 0.04,
            height: height,
            length: CGFloat(brick.depth) * unit - 0.04,
            chamferRadius: 0.04
        )
        box.firstMaterial?.diffuse.contents = brick.color

        let node = SCNNode(geometry: box)
        node.name = "placedBrick"
        let centerX = Float(brick.gridX) + Float(brick.width - 1) * 0.5
        let centerY = Float(brick.gridY) * Float(height) + Float(height * 0.5)
        let centerZ = Float(brick.gridZ) + Float(brick.depth - 1) * 0.5
        node.position = SCNVector3(centerX, centerY, centerZ)

        // Add LEGO studs on top
        for dx in 0..<brick.width {
            for dz in 0..<brick.depth {
                let stud = SCNCylinder(radius: 0.22, height: 0.14)
                stud.firstMaterial?.diffuse.contents = brick.color
                let studNode = SCNNode(geometry: stud)
                studNode.name = "placedBrick"
                studNode.position = SCNVector3(
                    Float(dx) - Float(brick.width - 1) * 0.5,
                    Float(height * 0.5 + 0.07),
                    Float(dz) - Float(brick.depth - 1) * 0.5
                )
                node.addChildNode(studNode)
            }
        }

        return node
    }

    @MainActor
    final class Coordinator: NSObject {
        var onTapLocation: (Int, Int, Int) -> Void
        weak var sceneView: SCNView?

        init(onTapLocation: @escaping (Int, Int, Int) -> Void) {
            self.onTapLocation = onTapLocation
        }

        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let sceneView else { return }
            let location = gesture.location(in: sceneView)
            let hits = sceneView.hitTest(location, options: [.searchMode: SCNHitTestSearchMode.closest.rawValue])
            guard let hit = hits.first else { return }

            let world = hit.worldCoordinates
            let gx = Int(round(world.x))
            let gz = Int(round(world.z))
            let gy: Int
            if hit.node.name == "placedBrick" {
                gy = max(1, Int(round(world.y / 0.75)))
            } else {
                gy = 0
            }
            onTapLocation(gx, gy, gz)
        }
    }
}
