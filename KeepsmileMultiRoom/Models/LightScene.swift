import SwiftUI

struct LightScene: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let emoji: String
    let color: Color
    let brightness: Double   // 0–100
    
    // Convert SwiftUI Color to RGB UInt8 (simple sRGB)
    func rgbComponents() -> (UInt8, UInt8, UInt8) {
        #if os(iOS)
        let ui = UIColor(color)
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0
        ui.getRed(&r, green: &g, blue: &b, alpha: &a)
        let rr = UInt8(max(0, min(255, r * 255)))
        let gg = UInt8(max(0, min(255, g * 255)))
        let bb = UInt8(max(0, min(255, b * 255)))
        return (rr, gg, bb)
        #else
        return (255, 255, 255)
        #endif
    }
    
    var brightnessByte: UInt8 {
        let clamped = max(0, min(100, brightness))
        return UInt8(clamped)
    }
    
    static let presets: [LightScene] = [
        LightScene(
            name: "Chill",
            emoji: "🌙",
            color: Color(red: 0.3, green: 0.5, blue: 1.0),
            brightness: 35
        ),
        LightScene(
            name: "Sleep",
            emoji: "😴",
            color: Color(red: 1.0, green: 0.0, blue: 0.0),
            brightness: 20
        ),
        LightScene(
            name: "Focus",
            emoji: "💡",
            color: Color.white,
            brightness: 90
        ),
        LightScene(
            name: "Warm Night",
            emoji: "🔥",
            color: Color(red: 1.0, green: 0.6, blue: 0.2),
            brightness: 60
        ),
        LightScene(
            name: "Party",
            emoji: "🎉",
            color: Color(red: 0.9, green: 0.0, blue: 0.8),
            brightness: 80
        )
    ]
}
