import SwiftUI

struct ContentView: View {
    @EnvironmentObject var healthManager: HealthManager
    @EnvironmentObject var bluetoothService: BluetoothService

    var body: some View {
        VStack(spacing: 24) {
            Text("SWearCompanionApp").font(.title)
            Text(bluetoothService.statusMessage)
                .font(.headline)
                .padding()

            if let devName = bluetoothService.deviceName {
                Text("Device: \(devName)")
                    .foregroundColor(.secondary)
            }

            if let bpm = bluetoothService.heartRateValue {
                Text("\(bpm) BPM")
                    .font(.system(size: 48, weight: .bold))
            } else {
                Text("Waiting for heart rate data...")
                    .foregroundColor(.gray)
            }

            Button("Save to Health") {
                if let bpm = bluetoothService.heartRateValue {
                    healthManager.writeHeartRate(Double(bpm), at: Date())
                }
            }
            .padding(.top)

            Spacer()
        }
        .padding()
    }
}
