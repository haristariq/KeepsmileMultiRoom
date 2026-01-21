import SwiftUI

struct RoomDetailView: View {
    let roomId: UUID
    
    @EnvironmentObject var store: DevicesStore
    @Environment(\.dismiss) private var dismiss
    
    @State private var localColor: Color = .white
    @State private var localBrightness: Double = 80
    @State private var nameDraft: String = ""
    @State private var selectedScene: LightScene? = nil
    @State private var isEditing: Bool = false
    
    private var room: RoomDevice? {
        store.rooms.first(where: { $0.id == roomId })
    }
    
    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [Color.black, Color(red: 0.1, green: 0.1, blue: 0.15)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    if let room = room {
                        roomHeader(room: room)
                        scenesCard
                        powerCard
                        colorCard
                    } else {
                        unavailableCard
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle(room?.displayName ?? "Room")
        .navigationBarTitleDisplayMode(.large)
        .preferredColorScheme(.dark)
        .onAppear {
            if let room = room {
                nameDraft = room.displayName
            }
        }
    }
    
    // MARK: - Room Header
    private func roomHeader(room: RoomDevice) -> some View {
        VStack(spacing: 16) {
            // Large icon
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(colors: [.cyan.opacity(0.3), .blue.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 80, height: 80)
                
                Image(systemName: room.iconName)
                    .font(.system(size: 36, weight: .medium))
                    .foregroundColor(.cyan)
            }
            
            // Editable name
            if isEditing {
                HStack {
                    TextField("Room Name", text: $nameDraft)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                    Button {
                        store.renameRoom(id: roomId, to: nameDraft)
                        isEditing = false
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.green)
                    }
                }
            } else {
                Button {
                    isEditing = true
                } label: {
                    HStack(spacing: 8) {
                        Text(room.displayName)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Image(systemName: "pencil.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            // Connection status
            HStack(spacing: 8) {
                Circle()
                    .fill(room.isConnected ? Color.green : Color.gray)
                    .frame(width: 10, height: 10)
                
                Text(room.isConnected ? "Connected" : "Offline")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(room.isConnected ? .green : .gray)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.05))
            .clipShape(Capsule())
        }
        .padding(.vertical, 10)
    }
    
    // MARK: - Scenes Card
    private var scenesCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Scenes", icon: "sparkles")
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(LightScene.presets) { scene in
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                selectedScene = scene
                            }
                            store.applyScene(scene, to: roomId)
                        } label: {
                            SceneChipView(scene: scene, isSelected: selectedScene == scene)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .padding(20)
        .background(glassCard)
    }
    
    // MARK: - Power Card
    private var powerCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader(title: "Power", icon: "bolt.fill")
            
            HStack(spacing: 12) {
                Button {
                    store.setPower(for: roomId, on: true)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "power")
                            .font(.system(size: 18, weight: .semibold))
                        Text("On")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [.cyan, .green], startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                
                Button {
                    store.setPower(for: roomId, on: false)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "power.slash")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Off")
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.white.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
                }
            }
        }
        .padding(20)
        .background(glassCard)
    }
    
    // MARK: - Color Card
    private var colorCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionHeader(title: "Color & Brightness", icon: "paintpalette.fill")
            
            // Color picker
            HStack {
                Text("Color")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                ColorPicker("", selection: $localColor, supportsOpacity: false)
                    .labelsHidden()
                    .scaleEffect(1.2)
            }
            
            // Brightness slider
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Brightness")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    Spacer()
                    Text("\(Int(localBrightness))%")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundColor(.cyan)
                }
                
                Slider(value: $localBrightness, in: 1...100, step: 1)
                    .tint(.cyan)
            }
            
            // Apply button
            Button {
                let (r, g, b) = colorToRGB(localColor)
                store.setColor(
                    for: roomId,
                    r: r, g: g, b: b,
                    brightness: UInt8(localBrightness)
                )
                selectedScene = nil
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Apply")
                        .font(.system(size: 15, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(20)
        .background(glassCard)
    }
    
    // MARK: - Unavailable Card
    private var unavailableCard: some View {
        VStack(spacing: 16) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(.orange)
            
            Text("Device Unavailable")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            
            Text("This device is not currently connected")
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(glassCard)
    }
    
    // MARK: - Helpers
    private var glassCard: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.white.opacity(0.05))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
            )
    }
    
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.cyan)
            
            Text(title)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
        }
    }
    
    private func colorToRGB(_ color: Color) -> (UInt8, UInt8, UInt8) {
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
}
