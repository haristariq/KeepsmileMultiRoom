import SwiftUI

struct RoomDetailView: View {
    let roomId: UUID
    
    @EnvironmentObject var store: DevicesStore
    
    @State private var localColor: Color = .white
    @State private var localBrightness: Double = 80
    @State private var nameDraft: String = ""
    @State private var selectedScene: LightScene? = nil
    
    private var room: RoomDevice? {
        store.rooms.first(where: { $0.id == roomId })
    }
    
    var body: some View {
        Form {
            if let room = room {
                Section("Room") {
                    HStack {
                        Image(systemName: room.iconName)
                            .foregroundColor(.blue)
                        TextField("Name", text: Binding(
                            get: { nameDraft.isEmpty ? room.displayName : nameDraft },
                            set: { nameDraft = $0 }
                        ), onCommit: {
                            store.renameRoom(id: roomId, to: nameDraft)
                        })
                    }
                    
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(room.isConnected ? "Connected" : "Offline")
                            .foregroundColor(room.isConnected ? .green : .secondary)
                    }
                }
            } else {
                Section {
                    Text("This device is not currently available.")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Scenes") {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(LightScene.presets) { scene in
                            Button {
                                selectedScene = scene
                                store.applyScene(scene, to: roomId)
                            } label: {
                                SceneChipView(scene: scene, isSelected: selectedScene == scene)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            
            Section("Power") {
                HStack {
                    Button {
                        store.setPower(for: roomId, on: true)
                    } label: {
                        Label("On", systemImage: "power")
                    }
                    Button {
                        store.setPower(for: roomId, on: false)
                    } label: {
                        Label("Off", systemImage: "power.slash")
                    }
                }
            }
            
            Section("Color & Brightness") {
                ColorPicker("Color", selection: $localColor, supportsOpacity: false)
                
                HStack {
                    Text("Brightness")
                    Slider(value: $localBrightness, in: 1...100, step: 1)
                }
                
                Button {
                    let (r, g, b) = colorToRGB(localColor)
                    store.setColor(
                        for: roomId,
                        r: r,
                        g: g,
                        b: b,
                        brightness: UInt8(localBrightness)
                    )
                    selectedScene = nil
                } label: {
                    Label("Apply", systemImage: "sparkles")
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(room?.displayName ?? "Room")
        .onAppear {
            if let room = room {
                nameDraft = room.displayName
            }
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
