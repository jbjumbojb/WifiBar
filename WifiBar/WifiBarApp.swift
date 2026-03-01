import SwiftUI
import CoreWLAN
import Combine
import CoreLocation
import UserNotifications

@main
struct WiFiBarApp: App {

    @StateObject private var wifiMonitor = WiFiMonitor()

    var body: some Scene {
        MenuBarExtra {
            Button("Refresh") {
                wifiMonitor.updateWiFi()
            }

            Divider()

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        } label: {
            Text("📶 \(wifiMonitor.ssid)")
        }
    }
}

class WiFiMonitor: NSObject, ObservableObject, CLLocationManagerDelegate {

    @Published var ssid: String = "Loading..."
    private var previousSSID: String?

    private let locationManager = CLLocationManager()

    override init() {
        super.init()

        requestNotificationPermission()

        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()

        updateWiFi()

        Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
            self.updateWiFi()
        }
    }

    // MARK: - Notification Permission
    private func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if granted {
                print("Notification permission granted")
            }
        }
    }

    // MARK: - Location Authorization
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        updateWiFi()
    }

    // MARK: - WiFi Update
    func updateWiFi() {
        let client = CWWiFiClient.shared()

        guard let interface = client.interface(withName: "en0") else {
            updateSSID("Interface Not Found")
            return
        }

        if let name = interface.ssid() {
            updateSSID(name)
        } else {
            updateSSID("Not Connected")
        }
    }

    // MARK: - SSID Change Detection
    private func updateSSID(_ newSSID: String) {
        DispatchQueue.main.async {
            if self.previousSSID != nil && self.previousSSID != newSSID {
                self.sendNotification(from: self.previousSSID!, to: newSSID)
            }

            self.previousSSID = newSSID
            self.ssid = newSSID
        }
    }

    // MARK: - Send Notification
    private func sendNotification(from oldSSID: String, to newSSID: String) {
        let content = UNMutableNotificationContent()
        content.title = "Wi-Fi Changed"
        content.body = "From: \(oldSSID)\nTo: \(newSSID)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
