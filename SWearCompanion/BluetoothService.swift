import Foundation
import CoreBluetooth

class BluetoothService: NSObject, ObservableObject, CBCentralManagerDelegate, CBPeripheralDelegate {
    @Published var statusMessage: String = "Initializing Bluetooth..."
    @Published var heartRateValue: Int? = nil
    @Published var deviceName: String? = nil
    private var centralManager: CBCentralManager!
    private var targetPeripheral: CBPeripheral?
    private let heartRateServiceCBUUID = CBUUID(string: "180D")
    private let heartRateMeasurementCBUUID = CBUUID(string: "2A37")

    override init() {
        super.init()
        centralManager = CBCentralManager(delegate: self, queue: nil)
    }

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            statusMessage = "Scanning for BLE devices..."
            centralManager.scanForPeripherals(withServices: nil, options: nil)
        } else {
            statusMessage = "Bluetooth not available"
        }
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any], rssi RSSI: NSNumber) {
        if let name = peripheral.name, name.contains("Galaxy") || name.contains("Watch") {
            statusMessage = "Found device: \(name), connecting..."
            deviceName = name
            centralManager.stopScan()
            targetPeripheral = peripheral
            targetPeripheral?.delegate = self
            centralManager.connect(peripheral, options: nil)
        }
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        statusMessage = "Connected to \(peripheral.name ?? "device")"
        heartRateValue = nil
        peripheral.discoverServices([heartRateServiceCBUUID])
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        statusMessage = "Failed to connect."
        heartRateValue = nil
        centralManager.scanForPeripherals(withServices: nil, options: nil)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else {
            statusMessage = "No services found"
            return
        }
        for service in services where service.uuid == heartRateServiceCBUUID {
            statusMessage = "Heart Rate service found, discovering characteristics..."
            peripheral.discoverCharacteristics([heartRateMeasurementCBUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristics = service.characteristics else {
            statusMessage = "No characteristics found"
            return
        }
        for characteristic in characteristics where characteristic.uuid == heartRateMeasurementCBUUID {
            statusMessage = "Subscribing to heart rate data..."
            peripheral.setNotifyValue(true, for: characteristic)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        guard let data = characteristic.value else { return }
        let bpm = parseHeartRate(from: data)
        heartRateValue = bpm
        statusMessage = "Heart Rate: \(bpm) BPM"
        //store heart rate to apple health also
        let healthManager = HealthManager()
        healthManager.writeHeartRate(Double(bpm), at: Date())
    }

    // Standard BLE Heart Rate Measurement parser
    private func parseHeartRate(from data: Data) -> Int {
        let bytes = [UInt8](data)
        guard !bytes.isEmpty else { return 0 }
        let flag = bytes[0]
        let isTwoByte = (flag & 0x01) == 1
        if isTwoByte && bytes.count >= 3 {
            return Int(UInt16(bytes[1]) | UInt16(bytes[2]) << 8)
        } else if bytes.count >= 2 {
            return Int(bytes[1])
        }
        return 0
    }
}
