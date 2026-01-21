import Foundation
import CoreBluetooth
import Combine

class DevicesStore: ObservableObject {
    @Published var rooms: [RoomDevice] = []
    
    let controller: KS03Controller
    private var cancellables = Set<AnyCancellable>()
    
    private let namesKey = "roomNamesByUUID"
    private var namesById: [UUID: String] = [:]
    
    init(controller: KS03Controller) {
        self.controller = controller
        loadNames()
        
        controller.$peripherals
            .receive(on: DispatchQueue.main)
            .sink { [weak self] peripherals in
                self?.syncRooms(with: peripherals)
            }
            .store(in: &cancellables)
        
        controller.$connectedIds
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                self?.updateConnectionStates(connected: connected)
            }
            .store(in: &cancellables)
    }
    
    private func loadNames() {
        if let data = UserDefaults.standard.data(forKey: namesKey),
           let decoded = try? JSONDecoder().decode([UUID: String].self, from: data) {
            namesById = decoded
        }
    }
    
    private func saveNames() {
        if let data = try? JSONEncoder().encode(namesById) {
            UserDefaults.standard.set(data, forKey: namesKey)
        }
    }
    
    private func syncRooms(with peripherals: [CBPeripheral]) {
        var updated: [RoomDevice] = []
        
        for p in peripherals {
            let id = p.identifier
            let defaultName = p.name ?? "KS03 Light"
            let displayName = namesById[id] ?? defaultName
            let isConnected = controller.connectedIds.contains(id)
            
            let room = RoomDevice(
                id: id,
                displayName: displayName,
                peripheral: p,
                isConnected: isConnected
            )
            updated.append(room)
        }
        
        rooms = updated.sorted { $0.displayName < $1.displayName }
    }
    
    private func updateConnectionStates(connected: Set<UUID>) {
        rooms = rooms.map { room in
            var copy = room
            copy.isConnected = connected.contains(room.id)
            return copy
        }
    }
    
    func renameRoom(id: UUID, to newName: String) {
        namesById[id] = newName
        saveNames()
        
        if let index = rooms.firstIndex(where: { $0.id == id }) {
            rooms[index].displayName = newName
            rooms.sort { $0.displayName < $1.displayName }
        }
    }
    
    // MARK: - Command passthrough
    
    func setPower(for roomId: UUID, on: Bool) {
        controller.setPower(for: roomId, on: on)
    }
    
    func setColor(for roomId: UUID,
                  r: UInt8, g: UInt8, b: UInt8,
                  brightness: UInt8) {
        controller.setColor(for: roomId, r: r, g: g, b: b, brightness: brightness)
    }
    
    func allOn() { controller.broadcastPower(on: true) }
    func allOff() { controller.broadcastPower(on: false) }
    
    func applySceneToAll(_ scene: LightScene) {
        let (r, g, b) = scene.rgbComponents()
        controller.broadcastColor(
            r: r,
            g: g,
            b: b,
            brightness: scene.brightnessByte
        )
    }
    
    func applyScene(_ scene: LightScene, to roomId: UUID) {
        let (r, g, b) = scene.rgbComponents()
        controller.setColor(
            for: roomId,
            r: r,
            g: g,
            b: b,
            brightness: scene.brightnessByte
        )
    }
}
