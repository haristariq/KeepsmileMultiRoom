# KeepsmileMultiRoom

A modern iOS app for controlling Keepsmile KS03 Bluetooth LED strips across multiple rooms.

![iOS 16+](https://img.shields.io/badge/iOS-16%2B-blue)
![Swift 5](https://img.shields.io/badge/Swift-5-orange)
![SwiftUI](https://img.shields.io/badge/SwiftUI-4-green)

## ✨ Features

### 🏠 Multi-Room Control
- Automatically discovers all KS03~ LED strips in range
- Rename each device to match your room (Bedroom, Living Room, etc.)
- View connection status for each device
- Control rooms individually or all at once

### 🎨 Scene Presets
- **Sleep** - Deep red (255, 0, 0) at 20% brightness for nighttime
- **Chill** - Cool blue ambiance at 35% brightness
- **Focus** - Bright white light at 90% brightness
- **Warm Night** - Cozy orange glow at 60% brightness
- **Party** - Vibrant purple/pink at 80% brightness

### 🎛️ Controls
- **All On / All Off** - One-tap power control for all devices
- **Global Color Picker** - Set any color across all rooms
- **Quick Colors** - Preset buttons for Red, White, Yellow
- **Brightness Slider** - Adjust brightness from 1-100%

### 💎 Modern UI
- Dark gradient background with glassmorphism effects
- Animated scene selection with spring animations
- Bottom sheet rooms navigator
- Device count badge
- Inline room renaming

---

## 📱 Requirements

- iOS 16.0 or later
- iPhone with Bluetooth 4.0+
- Keepsmile KS03~ LED strips

---

## 🚀 Installation

### 1. Clone the Repository
```bash
git clone https://github.com/yourusername/KeepsmileMultiRoom.git
cd KeepsmileMultiRoom
```

### 2. Open in Xcode
```bash
open KeepsmileMultiRoom.xcodeproj
```

### 3. Configure Signing
1. Select the project in Xcode navigator
2. Go to **Signing & Capabilities** tab
3. Select your **Team** (personal or organization)
4. Let Xcode manage signing automatically

### 4. Add Bluetooth Permissions
In the **Info** tab, ensure these keys exist:
- `NSBluetoothAlwaysUsageDescription` → "Controls your LED lights"
- `NSBluetoothPeripheralUsageDescription` → "Controls your LED lights"

### 5. Build & Run
1. Connect your iPhone via USB (or use wireless debugging)
2. Select your device from the dropdown
3. Press **⌘R** to build and run

---

## 🔧 Project Structure

```
KeepsmileMultiRoom/
├── KeepsmileMultiRoomApp.swift   # App entry point
├── Bluetooth/
│   └── KS03Controller.swift       # BLE scanning & commands
├── Models/
│   ├── LightScene.swift           # Scene presets & RGB conversion
│   └── RoomDevice.swift           # Room device model
├── Store/
│   └── DevicesStore.swift         # State management & persistence
└── Views/
    ├── RootView.swift             # Main dashboard
    ├── RoomDetailView.swift       # Individual room controls
    └── SceneChipView.swift        # Scene selection chip
```

---

## 📡 KS03 BLE Protocol

### Service & Characteristic UUIDs
- **Service UUID:** `0000AFD0-0000-1000-8000-00805F9B34FB`
- **Write Characteristic:** `0000AFD1-0000-1000-8000-00805F9B34FB`

### Commands

**Power On/Off:**
```
[0x5B, op, 0x00, 0xB5]
op = 0xF0 for ON
op = 0x0F for OFF
```

**Set Color + Brightness:**
```
[0x5A, 0x00, 0x01, R, G, B, 0x00, brightness, 0x00, 0xA5]
R, G, B: 0–255
brightness: 0–100
```

---

## 📝 Usage

1. **Power on your KS03 LED strips**
2. **Launch the app** - it will automatically scan for devices
3. **Tap the rooms button** (top right) to see discovered devices
4. **Rename rooms** by tapping on a room and editing the name
5. **Apply scenes** with one tap, or customize with color picker
6. **Control all rooms** with the All On/Off buttons

---

## 🛠️ Troubleshooting

| Issue | Solution |
|-------|----------|
| No devices found | Ensure LED strips are powered on and Bluetooth is enabled |
| Device shows "Offline" | Move closer to the device or restart the LED strip |
| Color not changing | Ensure the device is connected (green indicator) |
| App crashes on launch | Check Bluetooth permissions in Settings → Privacy |

---

## 📄 License

MIT License - Feel free to use and modify for personal or commercial use.

---

## 🙏 Acknowledgments

- Based on https://github.com/tre508/KeepsmileMultiRoom 
