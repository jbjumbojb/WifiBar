import SwiftUI
import CoreWLAN
import Combine
import CoreLocation
import UserNotifications
import Network

@main
struct WiFiBarApp: App {

    @StateObject private var wifiMonitor = WiFiMonitor()
    @AppStorage("ipMonitoringEnabled") private var ipMonitoringEnabled = false

    var body: some Scene {
        MenuBarExtra {
            Button("Refresh") {
                wifiMonitor.updateWiFi()
                if ipMonitoringEnabled {
                    wifiMonitor.updateIP()
                }
            }

            Divider()

            if ipMonitoringEnabled {
                Text("🌐 IP: \(wifiMonitor.currentIP)")
                Divider()
            }

            Toggle("Monitor IP Changes", isOn: $ipMonitoringEnabled)
                .onChange(of: ipMonitoringEnabled) { _, newValue in
                    wifiMonitor.setIPMonitoringEnabled(newValue)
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
    @Published var currentIP: String = "Loading..."

    private var previousSSID: String?
    private var previousIP: String?

    private let locationManager = CLLocationManager()
    private var ipCheckTimer: Timer?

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

    func setIPMonitoringEnabled(_ enabled: Bool) {
        if enabled {
            updateIP()
            ipCheckTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
                self.updateIP()
            }
        } else {
            ipCheckTimer?.invalidate()
            ipCheckTimer = nil
            currentIP = "Loading..."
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

    // MARK: - IP Update
    func updateIP() {
        let url = URL(string: "https://icanhazip.com")!
        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async {
                    self.currentIP = "Error"
                }
                return
            }

            guard let data = data, let ipString = String(data: data, encoding: .utf8) else {
                return
            }

            let ip = ipString.trimmingCharacters(in: .whitespacesAndNewlines)

            DispatchQueue.main.async {
                if self.previousIP != nil && self.previousIP != ip {
                    self.sendIPNotification(from: self.previousIP!, to: ip)
                }

                self.previousIP = ip
                self.currentIP = ip
            }
        }
        task.resume()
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

    // MARK: - Send IP Notification
    private func sendIPNotification(from oldIP: String, to newIP: String) {
        let content = UNMutableNotificationContent()
        content.title = "Internet IP Changed"
        content.body = "From: \(oldIP)\nTo: \(newIP)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request)
    }
}
