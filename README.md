# WifiBar

A macOS menu bar application that monitors Wi-Fi network changes and optionally tracks your public IP address.

## Features

- 📶 **Wi-Fi Network Monitoring** - Automatically detects when you connect to a different Wi-Fi network
- 🔔 **Change Notifications** - Sends system notifications when your Wi-Fi network changes
- 🌐 **IP Address Tracking** - Optional feature to monitor your public IP address changes
- ⚙️ **Configurable Settings** - Toggle IP monitoring on/off (disabled by default)
- 🔄 **Manual Refresh** - Refresh Wi-Fi and IP information on demand

## Installation

### Build from Source

1. Clone the repository:
```bash
git clone https://github.com/yourusername/WifiBar.git
cd WifiBar
```

2. Open in Xcode:
```bash
open WifiBar.xcodeproj
```

3. Build and run (`Cmd + R`)

### Build with xcodebuild

```bash
xcodebuild -project WifiBar.xcodeproj -scheme WifiBar -configuration Release
```

## Usage

Once running, WifiBar lives in your menu bar showing the current Wi-Fi network name:

### Menu Options

- **Refresh** - Manually refresh Wi-Fi and IP information
- **Monitor IP Changes** - Toggle IP monitoring on/off (default: OFF)
- **Quit** - Exit the application

### Enabling IP Monitoring

1. Click on the WifiBar icon in the menu bar
2. Toggle "Monitor IP Changes" to ON
3. The current public IP will be displayed
4. Notifications will be sent when your IP changes

### Permissions

On first launch, the app will request:
- **Location Permission** - Required to read the Wi-Fi SSID (network name)
- **Notification Permission** - Required to send change notifications

## How It Works

- Wi-Fi is checked every 5 seconds
- IP address is fetched from `https://icanhazip.com` every 60 seconds when monitoring is enabled
- All settings are persisted using `@AppStorage`

## Requirements

- macOS 13.0 or later (MenuBarExtra requires macOS 13+)
- Xcode 14.0 or later to build

## Project Structure

```
WifiBar/
├── WifiBarApp.swift       # Main app with WiFiMonitor class
├── ContentView.swift      # View placeholder
├── Info.plist             # App permissions and settings
└── Assets.xcassets/       # App resources
```

## License

MIT License
