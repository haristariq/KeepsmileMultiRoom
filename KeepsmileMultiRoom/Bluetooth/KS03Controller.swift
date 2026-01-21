import Foundation
import CoreBluetooth
import Combine

class KS03Controller: NSObject, ObservableObject {
    private var centralManager: CBCentralManager!
    
    // KS03 UUIDs
    private let serviceUUID  = CBUUID(string: "0000AFD0-0000-1000-8000-00805F9B34FB")
    private let writeUUID    = CBUUID(string: "0000AFD1-0000-1000-8000-00805F9B34FB")
    
    @Published var peripherals: [CBPeripheral] = []
    @Published var connectedIds: Set<UUID> = []
    
    // peripheral.id -> write characteristic
    private var writeChars: [UUID: CBCharacteristic] = [:]
    
    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: .main)
    }
    
    func startScan() {
        if centralManager.state == .poweredOn {
            centralManager.scanForPeripherals(withServices: nil, options: nil)
        }
    }
    
    func stopScan() {
        centralManager.stopScan()
    }
    
    private func isKS03(_ peripheral: CBPeripheral) -> Bool {
        if let name = peripheral.name {
            return name.hasPrefix("KS03")
        }
        return false
    }
    
    // MARK: - Commands
    
    func setPower(for id: UUID, on: Bool) {
        guard let char = writeChars[id],
              let peripheral = peripherals.first(where: { $0.identifier == id }) else { return }
        
        let op: UInt8 = on ? 0xF0 : 0x0F
        let bytes: [UInt8] = [0x5B, op, 0x00, 0xB5]
        peripheral.writeValue(Data(bytes), for: char, type: .withoutResponse)
    }
    
    func setColor(for id: UUID,
                  r: UInt8, g: UInt8, b: UInt8,
                  brightness: UInt8) {
        guard let char = writeChars[id],
              let peripheral = peripherals.first(where: { $0.identifier == id }) else { return }
        
        let clampedBrightness = max(0, min(100, Int(brightness)))
        let bytes: [UInt8] = [
            0x5A, 0x00, 0x01,
            r, g, b,
            0x00,
            UInt8(clampedBrightness),
            0x00,
            0xA5
        ]
        peripheral.writeValue(Data(bytes), for: char, type: .withoutResponse)
    }
    
    // For "All Rooms"
    func broadcastColor(r: UInt8, g: UInt8, b: UInt8, brightness: UInt8) {
        for id in connectedIds {
            setColor(for: id, r: r, g: g, b: b, brightness: brightness)
        }
    }
    
    func broadcastPower(on: Bool) {
        for id in connectedIds {
            setPower(for: id, on: on)
        }
    }
}

extension KS03Controller: CBCentralManagerDelegate, CBPeripheralDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            startScan()
        }
    }
    
    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {
        guard isKS03(peripheral) else { return }
        
        if !peripherals.contains(where: { $0.identifier == peripheral.identifier }) {
            peripherals.append(peripheral)
        }
        
        peripheral.delegate = self
        centralManager.connect(peripheral, options: nil)
    }
    
    func centralManager(_ central: CBCentralManager,
                        didConnect peripheral: CBPeripheral) {
        connectedIds.insert(peripheral.identifier)
        peripheral.discoverServices([serviceUUID])
    }
    
    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        // Could add retry logic here
    }
    
    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        connectedIds.remove(peripheral.identifier)
        // Optionally, attempt reconnect
        centralManager.connect(peripheral, options: nil)
    }
    
    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services where service.uuid == serviceUUID {
            peripheral.discoverCharacteristics([writeUUID], for: service)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        guard let chars = service.characteristics else { return }
        for c in chars where c.uuid == writeUUID {
            writeChars[peripheral.identifier] = c
        }
    }
}
