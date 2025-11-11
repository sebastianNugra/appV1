import 'package:app_pelu/screens/characters_page.dart';
import 'package:app_pelu/screens/menu_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:app_pelu/services/my_bluetooth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PantallaPrincipal extends StatefulWidget {
  final bool showBackButton;
  const PantallaPrincipal({super.key, this.showBackButton = true});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  final TextEditingController _nameController = TextEditingController();
  final MyBluetoothService _bluetoothService = MyBluetoothService();
  final FocusNode _nameFocusNode = FocusNode();

  bool _isEditingName = false;
  String _savedName = '';
  BluetoothDevice? _selectedDevice;

  @override
  void initState() {
    super.initState();
    // No hacer nada aquí, solo se guarda isProfileComplete cuando toca continuar
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _navigateToProfileScreen() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const ProfileScreen()));
  }

  void _navigateToMenuPage() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const MenuPage()),
    );
  }

  // Función para mostrar el diálogo de Bluetooth
  Future<void> _showBluetoothDialog() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark ? Colors.white : Colors.black87;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return _BluetoothScanDialog(
          bluetoothService: _bluetoothService,
          primaryText: primaryText,
          isDark: isDark,
          onDeviceSelected: (device) {
            setState(() {
              _selectedDevice = device;
            });
          },
        );
      },
    );
  }

  void _saveName() {
    _savedName = _nameController.text.trim();
  }

  void _toggleEditMode({bool autoFocus = false}) {
    if (_isEditingName) {
      _saveName();
      FocusManager.instance.primaryFocus?.unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Nombre guardado: ${_savedName.isNotEmpty ? _savedName : "(vacío)"}',
          ),
        ),
      );
    } else {
      if (autoFocus) {
        _nameFocusNode.requestFocus();
      }
    }
    _isEditingName = !_isEditingName;
  }

  Future<void> _handleContinue() async {
    final nameToSave = _nameController.text.trim();

    if (nameToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, ingresa tu nombre'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Guardar el nombre y marcar como completado
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('userName', nameToSave);
    await prefs.setBool('isProfileComplete', true);

    // Navegar a MenuPage
    _navigateToMenuPage();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF4F4F4);
    final primaryText = isDark ? Colors.white : Colors.black87;
    final lineColor = isDark ? Colors.white24 : Colors.grey[300];
    final iconColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: widget.showBackButton
            ? IconButton(
                icon: Icon(Icons.arrow_back, color: primaryText),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 20),
          child: Column(
            children: [
              // --- SECCIÓN SUPERIOR CENTRADA ---
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Avatar con lápiz
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 48,
                              backgroundColor: isDark
                                  ? const Color.fromARGB(255, 69, 29, 138)
                                      .withOpacity(0.18)
                                  : const Color(0xFFEAE2FF),
                              child: const Icon(
                                Icons.person_outline,
                                size: 64,
                                color: Color(0xFF6C4ED9),
                              ),
                            ),
                            GestureDetector(
                              onTap: _navigateToProfileScreen,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white : Colors.black,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  Icons.edit,
                                  size: 18,
                                  color: isDark ? Colors.black : Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 36),

                        // Label Name
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Name',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: primaryText,
                              fontSize: 14,
                            ),
                          ),
                        ),

                        // Campo de texto
                        GestureDetector(
                          onTap: () {
                            if (!_isEditingName) {
                              setState(() {
                                _toggleEditMode(autoFocus: true);
                              });
                            } else if (!_nameFocusNode.hasFocus) {
                              _nameFocusNode.requestFocus();
                            }
                          },
                          child: AbsorbPointer(
                            absorbing: !_isEditingName,
                            child: TextField(
                              controller: _nameController,
                              enabled: _isEditingName,
                              focusNode: _nameFocusNode,
                              style:
                                  TextStyle(color: primaryText, fontSize: 16),
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                if (_isEditingName) {
                                  setState(() {
                                    _toggleEditMode();
                                  });
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'Name',
                                hintStyle: TextStyle(
                                  color: primaryText.withOpacity(0.6),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.only(
                                  top: 8,
                                  bottom: 6,
                                ),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _isEditingName ? Icons.check : Icons.edit,
                                    color: iconColor,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _toggleEditMode(
                                          autoFocus: !_isEditingName);
                                    });
                                  },
                                ),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: lineColor!,
                                    width: 1.0,
                                  ),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide: BorderSide(
                                    color: primaryText,
                                    width: 1.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),

                        // Mostrar dispositivo conectado
                        if (_selectedDevice != null)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.green.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Conectado a:',
                                        style: TextStyle(
                                          color:
                                              primaryText.withOpacity(0.7),
                                          fontSize: 12,
                                        ),
                                      ),
                                      Text(
                                        _selectedDevice!.name.isNotEmpty
                                            ? _selectedDevice!.name
                                            : _selectedDevice!.id.toString(),
                                        style: TextStyle(
                                          color: primaryText,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              // --- SECCIÓN INFERIOR (BOTONES) ---
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _showBluetoothDialog,
                  icon: const Icon(Icons.bluetooth_searching),
                  label: const Text('Scan for devices'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF6C4ED9),
                    side: const BorderSide(
                        color: Color(0xFF6C4ED9), width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C4ED9),
                    foregroundColor: Colors.white,
                    elevation: 3,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Continuar',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget del diálogo de escaneo Bluetooth
class _BluetoothScanDialog extends StatefulWidget {
  final MyBluetoothService bluetoothService;
  final Color primaryText;
  final bool isDark;
  final Function(BluetoothDevice) onDeviceSelected;

  const _BluetoothScanDialog({
    required this.bluetoothService,
    required this.primaryText,
    required this.isDark,
    required this.onDeviceSelected,
  });

  @override
  State<_BluetoothScanDialog> createState() => _BluetoothScanDialogState();
}

class _BluetoothScanDialogState extends State<_BluetoothScanDialog> {
  List<ScanResult> _scanResults = [];
  bool _isScanning = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startScan();
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _scanResults = [];
      _error = null;
    });

    try {
      // Verificar si el Bluetooth está encendido
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        // Intentar solicitar que se encienda el Bluetooth
        try {
          // En Android 12+, esto muestra un diálogo del sistema
          await FlutterBluePlus.turnOn();
          // Esperar un poco para que se encienda
          await Future.delayed(const Duration(seconds: 1));
        } catch (e) {
          // Si falla o está en iOS, mostrar error
          setState(() {
            _error = 'Por favor, activa el Bluetooth manualmente';
            _isScanning = false;
          });
          return;
        }
      }

      // Iniciar escaneo
      widget.bluetoothService.scanForDevices().listen((results) {
        if (mounted) {
          setState(() {
            _scanResults = results;
          });
        }
      });

      // Esperar 4 segundos
      await Future.delayed(const Duration(seconds: 4));
      if (mounted) {
        setState(() => _isScanning = false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error al escanear: $e';
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _connectToDevice(BluetoothDevice device) async {
    try {
      await widget.bluetoothService.connectToDevice(device);
      widget.onDeviceSelected(device);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Conectado a ${device.name.isNotEmpty ? device.name : device.id}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al conectar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 500),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.bluetooth,
                    color: const Color(0xFF6C4ED9), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Dispositivos Bluetooth',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.primaryText,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, color: widget.primaryText),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Estado de escaneo
            if (_isScanning)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    CircularProgressIndicator(
                        color: const Color(0xFF6C4ED9)),
                    const SizedBox(height: 12),
                    Text(
                      'Buscando dispositivos...',
                      style: TextStyle(
                        color: widget.primaryText.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),

            // Error
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: widget.primaryText),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _startScan,
                      child: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),

            // Lista de dispositivos
            if (!_isScanning && _error == null)
              Expanded(
                child: _scanResults.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bluetooth_disabled,
                              size: 48,
                              color: widget.primaryText.withOpacity(0.3),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No se encontraron dispositivos',
                              style: TextStyle(
                                color: widget.primaryText.withOpacity(0.7),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton.icon(
                              onPressed: _startScan,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Volver a escanear'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: _scanResults.length,
                        itemBuilder: (context, index) {
                          final device = _scanResults[index].device;
                          return ListTile(
                            leading: Icon(
                              Icons.bluetooth,
                              color: const Color(0xFF6C4ED9),
                            ),
                            title: Text(
                              device.name.isNotEmpty
                                  ? device.name
                                  : 'Dispositivo desconocido',
                              style: TextStyle(
                                color: widget.primaryText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              device.id.toString(),
                              style: TextStyle(
                                color: widget.primaryText.withOpacity(0.6),
                                fontSize: 12,
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: widget.primaryText.withOpacity(0.5),
                            ),
                            onTap: () => _connectToDevice(device),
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