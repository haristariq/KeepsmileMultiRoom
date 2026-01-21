import SwiftUI

struct RootView: View {
    @StateObject private var controller = KS03Controller()
    @StateObject private var store: DevicesStore
    
    @State private var globalColor: Color = .white
    @State private var globalBrightness: Double = 80
    @State private var selectedScene: LightScene? = nil
    
    init() {
        let controller = KS03Controller()
        _controller = StateObject(wrappedValue: controller)
        _store = StateObject(wrappedValue: DevicesStore(controller: controller))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerSection
                    scenesSection
                    globalControlsSection
                    roomsSection
                }
                .padding()
            }
            .navigationTitle("Keepsmile")
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Multi-Room Control")
                .font(.title)
                .bold()
            Text("Control all your KS03 lights from one place.")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    private var scenesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Scenes")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(LightScene.presets) { scene in
                        Button {
                            selectedScene = scene
                            store.applySceneToAll(scene)
                        } label: {
                            SceneChipView(scene: scene, isSelected: selectedScene == scene)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
    
    private var globalControlsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("All Rooms")
                .font(.headline)
            
            HStack {
                Button {
                    store.allOn()
                } label: {
                    Label("All On", systemImage: "power")
                }
                .buttonStyle(.borderedProminent)
                
                Button {
                    store.allOff()
                } label: {
                    Label("All Off", systemImage: "power.slash")
                }
                .buttonStyle(.bordered)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Global Color")
                    .font(.subheadline)
                
                ColorPicker("Pick Color", selection: $globalColor, supportsOpacity: false)
                    .labelsHidden()
                
                HStack {
                    Text("Brightness")
                    Slider(value: $globalBrightness, in: 1...100, step: 1)
                }
                
                Button {
                    let (r, g, b) = colorToRGB(globalColor)
                    store.controller.broadcastColor(
                        r: r,
                        g: g,
                        b: b,
                        brightness: UInt8(globalBrightness)
                    )
                    selectedScene = nil
                } label: {
                    Label("Apply to All", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
    }
    
    private var roomsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Rooms")
                .font(.headline)
            
            if store.rooms.isEmpty {
                Text("Searching for KS03~ devices… make sure your strips are powered on.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            } else {
                ForEach(store.rooms) { room in
                    NavigationLink {
                        RoomDetailView(roomId: room.id)
                            .environmentObject(store)
                    } label: {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(Color.blue.opacity(0.15))
                                    .frame(width: 40, height: 40)
                                Image(systemName: room.iconName)
                                    .foregroundColor(.blue)
                            }
                            
                            VStack(alignment: .leading) {
                                Text(room.displayName)
                                    .font(.body)
                                Text(room.isConnected ? "Connected" : "Offline")
                                    .font(.caption)
                                    .foregroundColor(room.isConnected ? .green : .secondary)
                            }
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                        .padding(.vertical, 6)
                    }
                }
            }
        }
    }
    
    // MARK: - Helpers
    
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
