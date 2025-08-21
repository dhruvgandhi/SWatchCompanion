import SwiftUI

@main
struct SWearCompanionApp: App {
    @StateObject private var healthManager = HealthManager()
    @StateObject private var bluetoothService = BluetoothService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(healthManager)
                .environmentObject(bluetoothService)
                .onAppear {
                    healthManager.requestAuthorization()
                }
        }
    }
}
