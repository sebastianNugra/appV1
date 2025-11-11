import 'package:app_pelu/services/my_bluetooth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';


class UserRegisPage extends StatefulWidget {
  const UserRegisPage({super.key});

  @override
  State<UserRegisPage> createState() => _UserRegisPageState();
}

class _UserRegisPageState extends State<UserRegisPage> {
  final _nameController = TextEditingController();
  final MyBluetoothService _bluetoothService = MyBluetoothService();
  List<ScanResult> _devices = [];
  bool _isScanning = false;

  Future<void> _scanDevices() async {
    setState(() => _isScanning = true);
    await for (final results in _bluetoothService.scanForDevices()) {
      setState(() {
        _devices = results;
        _isScanning = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text("User Registration"),
        backgroundColor: isDark ? Colors.black : Colors.white,
        foregroundColor: isDark ? Colors.white : Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Your name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isScanning ? null : _scanDevices,
              icon: const Icon(Icons.bluetooth),
              label: Text(
                _isScanning ? "Scanning..." : "Scan Bluetooth Devices",
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _devices.isEmpty
                  ? const Center(child: Text("No devices found"))
                  : ListView.builder(
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        final device = _devices[index].device;
                        return ListTile(
                          title: Text(
                            device.platformName.isEmpty
                                ? "Unknown Device"
                                : device.platformName,
                          ),
                          subtitle: Text(device.remoteId.toString()),
                          trailing: ElevatedButton(
                            onPressed: () async {
                              await _bluetoothService.connectToDevice(device);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    "Connected to ${device.platformName}",
                                  ),
                                ),
                              );
                            },
                            child: const Text("Connect"),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
