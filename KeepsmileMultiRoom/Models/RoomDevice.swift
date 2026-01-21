import Foundation
import CoreBluetooth

struct RoomDevice: Identifiable, Hashable {
    let id: UUID           // matching peripheral.identifier
    var displayName: String
    var peripheral: CBPeripheral
    var isConnected: Bool = false
    
    // Simple helper to pick an SF Symbol based on name.
    var iconName: String {
        let lower = displayName.lowercased()
        if lower.contains("bed") {
            return "bed.double.fill"
        } else if lower.contains("living") || lower.contains("wohn") {
            return "sofa.fill"
        } else if lower.contains("kitchen") || lower.contains("küche") {
            return "fork.knife"
        } else if lower.contains("office") || lower.contains("büro") {
            return "desktopcomputer"
        } else {
            return "lightbulb.fill"
        }
    }
}
