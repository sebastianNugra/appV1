import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class MyBluetoothService {

  Stream<List<ScanResult>> scanForDevices() {
    FlutterBluePlus.startScan(timeout: const Duration(seconds: 4));
    return FlutterBluePlus.scanResults;
  }

  Future<void> connectToDevice(BluetoothDevice device) async {
    await device.connect();
  }

  Future<void> disconnectFromDevice(BluetoothDevice device) async {
    await device.disconnect();
  }

  Future<List<BluetoothDevice>> connectedDevices() async {
    return await FlutterBluePlus.connectedDevices;
  }
}
