import SwiftUI

struct RootView: View {
    @StateObject private var controller = KS03Controller()
    @StateObject private var store: DevicesStore
    
    @State private var globalColor: Color = .white
    @State private var globalBrightness: Double = 80
    @State private var selectedScene: LightScene? = nil
    @State private var showRoomsList: Bool = false
    
    init() {
        let controller = KS03Controller()
        _controller = StateObject(wrappedValue: controller)
        _store = StateObject(wrappedValue: DevicesStore(controller: controller))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.black, Color(red: 0.08, green: 0.08, blue: 0.12)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top bar with rooms button
                    topBar
                    
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 28) {
                            // Scenes (compact, single row)
                            scenesRow
                            
                            // Power toggle
                            powerToggle
                            
                            // Color & Brightness
                            colorBrightnessSection
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                    }
                }
            }
            .preferredColorScheme(.dark)
            .sheet(isPresented: $showRoomsList) {
                roomsSheet
            }
        }
        .tint(.cyan)
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Keepsmile")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Text("\(store.rooms.filter { $0.isConnected }.count) devices connected")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            // Rooms button
            Button {
                showRoomsList = true
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.1))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "square.stack.3d.up.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.cyan)
                    
                    // Badge
                    if !store.rooms.isEmpty {
                        Text("\(store.rooms.count)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.black)
                            .frame(width: 18, height: 18)
                            .background(Color.cyan)
                            .clipShape(Circle())
                            .offset(x: 14, y: -14)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }
    
    // MARK: - Scenes Row (Compact)
    private var scenesRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Scenes")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.gray)
                .textCase(.uppercase)
                .tracking(1)
            
            HStack(spacing: 8) {
                ForEach(LightScene.presets) { scene in
                    Button {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            selectedScene = scene
                        }
                        store.applySceneToAll(scene)
                    } label: {
                        VStack(spacing: 6) {
                            Text(scene.emoji)
                                .font(.system(size: 22))
                            Text(scene.name)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundColor(selectedScene == scene ? .white : .gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(selectedScene == scene ? scene.color.opacity(0.25) : Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(selectedScene == scene ? scene.color.opacity(0.6) : Color.clear, lineWidth: 1.5)
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Power Toggle
    private var powerToggle: some View {
        HStack(spacing: 12) {
            Button {
                store.allOn()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "power")
                        .font(.system(size: 20, weight: .semibold))
                    Text("All On")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(
                    LinearGradient(colors: [.cyan, Color(red: 0.2, green: 0.9, blue: 0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .shadow(color: .cyan.opacity(0.3), radius: 10, y: 5)
            }
            
            Button {
                store.allOff()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "moon.fill")
                        .font(.system(size: 20, weight: .semibold))
                    Text("All Off")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white.opacity(0.9))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(Color.white.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(Color.white.opacity(0.15), lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - Color & Brightness
    private var colorBrightnessSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Global Color")
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.gray)
                .textCase(.uppercase)
                .tracking(1)
            
            VStack(spacing: 20) {
                // Color row
                HStack {
                    HStack(spacing: 10) {
                        Image(systemName: "paintpalette.fill")
                            .font(.system(size: 16))
                            .foregroundColor(.purple)
                        Text("Color")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(.white)
                    }
                    
                    Spacer()
                    
                    ColorPicker("", selection: $globalColor, supportsOpacity: false)
                        .labelsHidden()
                        .scaleEffect(1.3)
                }
                
                // Quick color presets
                HStack(spacing: 10) {
                    Text("Quick:")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.gray)
                    
                    quickColorButton(color: Color(red: 1.0, green: 0.0, blue: 0.0))
                    quickColorButton(color: .white)
                    quickColorButton(color: .yellow)
                    
                    Spacer()
                }
                
                // Brightness row
                VStack(spacing: 12) {
                    HStack {
                        HStack(spacing: 10) {
                            Image(systemName: "sun.max.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.yellow)
                            Text("Brightness")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                        
                        Text("\(Int(globalBrightness))%")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundColor(.cyan)
                            .frame(width: 50, alignment: .trailing)
                    }
                    
                    // Custom slider track
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            // Track background
                            RoundedRectangle(cornerRadius: 6)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 12)
                            
                            // Filled track
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                                )
                                .frame(width: geo.size.width * (globalBrightness / 100), height: 12)
                        }
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { value in
                                    let pct = max(0, min(1, value.location.x / geo.size.width))
                                    globalBrightness = Double(pct * 100)
                                }
                        )
                    }
                    .frame(height: 12)
                }
                
                // Apply button
                Button {
                    let (r, g, b) = colorToRGB(globalColor)
                    store.controller.broadcastColor(
                        r: r, g: g, b: b,
                        brightness: UInt8(globalBrightness)
                    )
                    selectedScene = nil
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "wand.and.stars")
                            .font(.system(size: 16, weight: .semibold))
                        Text("Apply to All")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .shadow(color: .purple.opacity(0.3), radius: 8, y: 4)
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 22)
                    .fill(Color.white.opacity(0.04))
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
        }
    }
    
    // MARK: - Rooms Sheet
    private var roomsSheet: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.08, green: 0.08, blue: 0.1)
                    .ignoresSafeArea()
                
                if store.rooms.isEmpty {
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.2)
                            .tint(.cyan)
                        
                        Text("Searching for devices...")
                            .font(.system(size: 15))
                            .foregroundColor(.gray)
                    }
                } else {
                    List {
                        ForEach(store.rooms) { room in
                            NavigationLink {
                                RoomDetailView(roomId: room.id)
                                    .environmentObject(store)
                            } label: {
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.cyan.opacity(0.15))
                                            .frame(width: 44, height: 44)
                                        
                                        Image(systemName: room.iconName)
                                            .font(.system(size: 18))
                                            .foregroundColor(.cyan)
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(room.displayName)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                        
                                        HStack(spacing: 5) {
                                            Circle()
                                                .fill(room.isConnected ? Color.green : Color.gray)
                                                .frame(width: 7, height: 7)
                                            Text(room.isConnected ? "Connected" : "Offline")
                                                .font(.system(size: 12))
                                                .foregroundColor(room.isConnected ? .green : .gray)
                                        }
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                            .listRowBackground(Color.white.opacity(0.03))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Rooms")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        showRoomsList = false
                    }
                    .foregroundColor(.cyan)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .preferredColorScheme(.dark)
    }
    
    // MARK: - Helpers
    @ViewBuilder
    private func quickColorButton(color: Color) -> some View {
        Button {
            globalColor = color
        } label: {
            Circle()
                .fill(color)
                .frame(width: 32, height: 32)
                .overlay(
                    Circle()
                        .stroke(Color.cyan, lineWidth: 2)
                        .opacity(globalColor == color ? 1 : 0)
                )
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 1)
                        .opacity(globalColor == color ? 0 : 1)
                )
                .shadow(color: color.opacity(0.4), radius: 4, y: 2)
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
