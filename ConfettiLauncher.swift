import AppKit
import QuartzCore

struct ConfettiTuning {
    let effectLife: TimeInterval = 4.2
    let burstDuration: TimeInterval = 1.35
    let startHeightRatio: CGFloat = 0.08

    let birthRatePerColor: Float = 10
    let lifetime: Float = 3.6
    let lifetimeRange: Float = 1.0

    let velocity: CGFloat = 380
    let velocityRange: CGFloat = 120
    let gravityY: CGFloat = -85
    let lateralAcceleration: CGFloat = 120

    let emissionSpread: CGFloat = .pi / 4.2
    let alphaSpeed: Float = -0.3
}

final class ConfettiWindowController {
    private var windows: [NSWindow] = []
    private let tuning = ConfettiTuning()

    func run() {
        let screens = NSScreen.screens
        guard !screens.isEmpty else {
            NSApp.terminate(nil)
            return
        }

        for screen in screens {
            let window = makeWindow(for: screen)
            windows.append(window)
            window.orderFrontRegardless()
            addEmitter(to: window.contentView!)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + tuning.effectLife) {
            NSApp.terminate(nil)
        }
    }

    private func makeWindow(for screen: NSScreen) -> NSWindow {
        let frame = screen.frame
        let style: NSWindow.StyleMask = [.borderless]
        let window = NSWindow(contentRect: frame, styleMask: style, backing: .buffered, defer: false)
        window.level = .screenSaver
        window.backgroundColor = .clear
        window.isOpaque = false
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        window.isReleasedWhenClosed = false

        let content = NSView(frame: NSRect(origin: .zero, size: frame.size))
        content.wantsLayer = true
        content.layer?.backgroundColor = NSColor.clear.cgColor
        window.contentView = content
        return window
    }

    private func addEmitter(to view: NSView) {
        guard let root = view.layer else { return }

        let leftY = root.bounds.minY + root.bounds.height * tuning.startHeightRatio
        let rightY = root.bounds.minY + root.bounds.height * tuning.startHeightRatio

        let leftCells = confettiCells(xAcceleration: tuning.lateralAcceleration)
        let rightCells = confettiCells(xAcceleration: -tuning.lateralAcceleration)

        let left = CAEmitterLayer()
        left.emitterShape = .point
        left.renderMode = .oldestLast
        left.emitterPosition = CGPoint(x: root.bounds.minX + 24, y: leftY)
        left.emitterCells = leftCells

        let right = CAEmitterLayer()
        right.emitterShape = .point
        right.renderMode = .oldestLast
        right.emitterPosition = CGPoint(x: root.bounds.maxX - 24, y: rightY)
        right.emitterCells = rightCells

        root.addSublayer(left)
        root.addSublayer(right)

        DispatchQueue.main.asyncAfter(deadline: .now() + tuning.burstDuration) {
            left.birthRate = 0
            right.birthRate = 0
        }
    }

    private func confettiCells(xAcceleration: CGFloat) -> [CAEmitterCell] {
        let image = particleImage().cgImage(forProposedRect: nil, context: nil, hints: nil)
        return palette().map { color in
            let cell = CAEmitterCell()
            cell.contents = image
            cell.birthRate = tuning.birthRatePerColor
            cell.lifetime = tuning.lifetime
            cell.lifetimeRange = tuning.lifetimeRange
            cell.velocity = tuning.velocity
            cell.velocityRange = tuning.velocityRange
            cell.emissionLongitude = .pi / 2
            cell.emissionRange = tuning.emissionSpread
            cell.yAcceleration = tuning.gravityY
            cell.xAcceleration = xAcceleration
            cell.spin = 4
            cell.spinRange = 7
            cell.scale = 0.65
            cell.scaleRange = 0.35
            cell.alphaSpeed = tuning.alphaSpeed
            cell.color = color.cgColor
            return cell
        }
    }

    private func particleImage() -> NSImage {
        let size = NSSize(width: 14, height: 8)
        let image = NSImage(size: size)
        image.lockFocus()
        let rect = NSRect(origin: .zero, size: size)
        NSColor.white.setFill()
        NSBezierPath(roundedRect: rect, xRadius: 2, yRadius: 2).fill()
        image.unlockFocus()
        return image
    }

    private func palette() -> [NSColor] {
        [
            NSColor(calibratedRed: 0.99, green: 0.34, blue: 0.30, alpha: 1),
            NSColor(calibratedRed: 0.20, green: 0.80, blue: 0.36, alpha: 1),
            NSColor(calibratedRed: 0.19, green: 0.52, blue: 0.98, alpha: 1),
            NSColor(calibratedRed: 1.00, green: 0.78, blue: 0.20, alpha: 1),
            NSColor(calibratedRed: 0.93, green: 0.30, blue: 0.77, alpha: 1)
        ]
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let delegate = ConfettiWindowController()
DispatchQueue.main.async {
    delegate.run()
}
app.run()
