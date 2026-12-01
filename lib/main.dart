import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_reactive_ble/flutter_reactive_ble.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const ToviApp());
}

// ======================================================
// TOVI APP
// ======================================================

class ToviApp extends StatelessWidget {
  const ToviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TOVI',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        colorScheme: ColorScheme.fromSeed(
          seedColor: accentColor,
          brightness: Brightness.dark,
          surface: cardColor,
        ),
        fontFamily: 'Roboto',
      ),
      home: const ToviHome(),
    );
  }
}

// ======================================================
// COLOURS
// ======================================================

const Color bgColor = Color(0xFF101211);
const Color cardColor = Color(0xFF191E1C);
const Color cardLight = Color(0xFF222926);
const Color accentColor = Color(0xFF80CFC0);
const Color secondaryText = Color(0xFF929B97);

// ======================================================
// EXPRESSION DATA
// ======================================================

class ToviExpression {
  final String name;
  final String emoji;
  final bool remotelySupported;

  const ToviExpression(
    this.name,
    this.emoji, {
    this.remotelySupported = true,
  });
}

const List<ToviExpression> toviExpressions = [
  ToviExpression('Neutral', '😐'),
  ToviExpression('Happy', '😊'),
  ToviExpression('Angry', '😠'),
  ToviExpression('Sleepy', '😴'),
  ToviExpression('Confused', '🤔'),
  ToviExpression('Excited', '🤩'),
  ToviExpression('Laughing', '😂'),
  ToviExpression('Curious', '🧐'),
  ToviExpression('Surprised', '😮'),
  ToviExpression('Mischievous', '😏'),
  ToviExpression('Shy', '😊'),
  ToviExpression('Bored', '😑'),
  ToviExpression('Proud', '😌'),
  ToviExpression('Annoyed', '🙄'),
  ToviExpression('Shock', '😱'),
  ToviExpression('Starstruck', '🤩'),
  ToviExpression('Suspicious', '🤨'),
  ToviExpression('Sad', '😢'),
  ToviExpression('Smug', '😏'),
  ToviExpression('Innocent', '🥺'),
  ToviExpression('Dizzy', '😵'),
  ToviExpression('Nervous', '😰'),
  ToviExpression('Wink', '😉'),
  ToviExpression('Love', '🥰'),
  ToviExpression('Scared', '😨'),
  ToviExpression('Unimpressed', '😒'),
];

ToviExpression expressionInfo(String name) {
  return toviExpressions.firstWhere(
    (item) => item.name == name,
    orElse: () => const ToviExpression('Neutral', '😐'),
  );
}

// ======================================================
// PRODUCT MODELS
// ======================================================

class ToviProduct {
  final String productId;
  final String name;
  final String category;
  final String description;
  final IconData icon;
  final List<String> features;

  const ToviProduct({
    required this.productId,
    required this.name,
    required this.category,
    required this.description,
    required this.icon,
    required this.features,
  });
}

class ToviDevice {
  final String serialNumber;
  final String productId;
  final String firmwareVersion;

  const ToviDevice({
    required this.serialNumber,
    required this.productId,
    required this.firmwareVersion,
  });
}

// ======================================================
// PRODUCT REGISTRY
// ======================================================

class ToviProductRegistry {
  static const List<ToviProduct> products = [
    ToviProduct(
      productId: 'TV-R1',
      name: 'TOVI R1',
      category: 'Smart Desktop Companion',
      description: 'Your little robotic companion.',
      icon: Icons.smart_toy_rounded,
      features: [
        '26 expressions',
        'Eye movement',
        'Personality modes',
        'Motion reactions',
        'Automatic idle behaviour',
      ],
    ),
  ];

  static ToviProduct? findProduct(String productId) {
    for (final product in products) {
      if (product.productId == productId) {
        return product;
      }
    }
    return null;
  }
}

// ======================================================
// BLE CONFIGURATION
// ======================================================

final Uuid toviServiceUuid =
    Uuid.parse('12345678-1234-1234-1234-1234567890AB');

final Uuid toviCharacteristicUuid =
    Uuid.parse('12345678-1234-1234-1234-1234567890AC');

final Uuid toviProductIdUuid =
    Uuid.parse('12345678-1234-1234-1234-1234567890AD');

// ======================================================
// MAIN PRODUCT DASHBOARD
// ======================================================

class ToviHome extends StatelessWidget {
  const ToviHome({super.key});

  void openR1(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const R1ProfileScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final products = ToviProductRegistry.products;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    height: 45,
                    width: 45,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.smart_toy_rounded,
                      color: accentColor,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'TOVI',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.account_circle_outlined,
                      color: secondaryText,
                      size: 27,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 42),
              const Text(
                'Your products.',
                style: TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Everything in your TOVI ecosystem.',
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  const Text(
                    'MY PRODUCTS',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${products.length} product',
                    style: const TextStyle(
                      color: secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ...products.map(
                (product) => ProductCard(
                  product: product,
                  onTap: () => openR1(context),
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'More TOVI products will be supported here.',
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 25,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(23),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.07),
                    ),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        color: accentColor,
                        size: 32,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Add a TOVI product',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Discover and register another device.',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 35),
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.hub_outlined,
                      color: accentColor,
                      size: 25,
                    ),
                    SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'One ecosystem.',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Your TOVI products, together in one place.',
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 12,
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
    );
  }
}

// ======================================================
// PRODUCT CARD
// ======================================================

class ProductCard extends StatelessWidget {
  final ToviProduct product;
  final VoidCallback onTap;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(23),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.12),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 125,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF080D0B),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Center(
                child: RobotFace(expression: 'Happy'),
              ),
            ),
            const SizedBox(height: 19),
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: accentColor,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              product.productId,
              style: const TextStyle(
                color: accentColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              product.category,
              style: const TextStyle(
                color: secondaryText,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(color: cardLight),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(
                  Icons.bluetooth,
                  size: 16,
                  color: secondaryText,
                ),
                SizedBox(width: 7),
                Text(
                  'Open product workspace',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// TOVI R1 PRODUCT PROFILE
// ======================================================

class R1ProfileScreen extends StatefulWidget {
  const R1ProfileScreen({super.key});

  @override
  State<R1ProfileScreen> createState() => _R1ProfileScreenState();
}

class _R1ProfileScreenState extends State<R1ProfileScreen> {
  int selectedTab = 0;

  String expression = 'Happy';
  String eyeDirection = 'Center';

  bool playfulMode = true;

  final FlutterReactiveBle _ble = FlutterReactiveBle();

  StreamSubscription<DiscoveredDevice>? _scanSubscription;
  StreamSubscription<ConnectionStateUpdate>? _connectionSubscription;
  Timer? _scanTimer;

  bool isConnected = false;
  bool isBusy = false;
  bool isSending = false;

  String connectionStatus = 'Offline';
  String? connectedDeviceId;

  QualifiedCharacteristic? _toviCharacteristic;
  QualifiedCharacteristic? _productIdCharacteristic;

  String deviceProductId = 'Not connected';
  bool isReadingProductId = false;

  @override
  void dispose() {
    _scanTimer?.cancel();
    _scanSubscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }

  // ====================================================
  // PERMISSIONS
  // ====================================================

  Future<bool> requestBluetoothPermissions() async {
    final scan = await Permission.bluetoothScan.request();
    final connect = await Permission.bluetoothConnect.request();

    if (!scan.isGranted || !connect.isGranted) {
      if (mounted) {
        showBleError(
          'Bluetooth permissions are required to connect to TOVI.',
        );
      }
      return false;
    }

    return true;
  }

  // ====================================================
  // CONNECT
  // ====================================================

  Future<void> connectToTovi() async {
    if (isBusy) return;

    if (isConnected) {
      await disconnectFromTovi();
      return;
    }

    setState(() {
      isBusy = true;
      connectionStatus = 'Checking Bluetooth...';
      deviceProductId = 'Not connected';
    });

    try {
      final granted = await requestBluetoothPermissions();

      if (!granted) {
        updateConnectionStatus('Offline');
        return;
      }

      if (_ble.status != BleStatus.ready) {
        updateConnectionStatus('Offline');
        showBleError('Please turn on Bluetooth and try again.');
        return;
      }

      if (!mounted) return;

      setState(() {
        connectionStatus = 'Searching for TOVI...';
      });

      startScanning();
    } catch (e) {
      updateConnectionStatus('Offline');
      showBleError('Bluetooth error: $e');
    }
  }

  // ====================================================
  // SCAN
  // ====================================================

  void startScanning() {
    _scanTimer?.cancel();
    _scanSubscription?.cancel();

    _scanSubscription = _ble
        .scanForDevices(
          withServices: [toviServiceUuid],
          scanMode: ScanMode.lowLatency,
        )
        .listen(
      (device) async {
        if (device.name.isNotEmpty &&
            device.name.toUpperCase() != 'TOVI') {
          return;
        }

        _scanTimer?.cancel();
        await _scanSubscription?.cancel();
        _scanSubscription = null;

        if (!mounted) return;

        setState(() {
          connectionStatus = 'TOVI found! Connecting...';
          connectedDeviceId = device.id;
        });

        connectToDevice(device.id);
      },
      onError: (error) {
        _scanTimer?.cancel();
        updateConnectionStatus('Offline');
        showBleError('Scan failed: $error');
      },
    );

    _scanTimer = Timer(const Duration(seconds: 15), () async {
      await _scanSubscription?.cancel();
      _scanSubscription = null;

      if (!mounted || isConnected) return;

      updateConnectionStatus('Offline');

      showBleError(
        'TOVI was not found. Check that the robot is powered on.',
      );
    });
  }

  // ====================================================
  // CONNECT TO ESP32
  // ====================================================

  void connectToDevice(String deviceId) {
    _connectionSubscription?.cancel();

    _connectionSubscription = _ble
        .connectToDevice(
          id: deviceId,
          servicesWithCharacteristicsToDiscover: {
            toviServiceUuid: [
              toviCharacteristicUuid,
              toviProductIdUuid,
            ],
          },
          connectionTimeout: const Duration(seconds: 10),
        )
        .listen(
      (update) {
        if (!mounted) return;

        if (update.connectionState ==
            DeviceConnectionState.connected) {
          _scanTimer?.cancel();

          setState(() {
            isConnected = true;
            isBusy = false;
            connectionStatus = 'Connected';
            connectedDeviceId = deviceId;

            _toviCharacteristic = QualifiedCharacteristic(
              deviceId: deviceId,
              serviceId: toviServiceUuid,
              characteristicId: toviCharacteristicUuid,
            );

            _productIdCharacteristic = QualifiedCharacteristic(
              deviceId: deviceId,
              serviceId: toviServiceUuid,
              characteristicId: toviProductIdUuid,
            );

            deviceProductId = 'Reading from device...';
          });

          readDeviceProductId();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('TOVI R1 connected successfully!'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } else if (update.connectionState ==
            DeviceConnectionState.connecting) {
          setState(() {
            connectionStatus = 'Connecting...';
          });
        } else if (update.connectionState ==
            DeviceConnectionState.disconnected) {
          setState(() {
            isConnected = false;
            isBusy = false;
            isSending = false;
            connectionStatus = 'Offline';
            connectedDeviceId = null;
            _toviCharacteristic = null;
            _productIdCharacteristic = null;
            deviceProductId = 'Not connected';
            isReadingProductId = false;
          });
        }
      },
      onError: (error) {
        updateConnectionStatus('Offline');
        showBleError('Connection failed: $error');
      },
    );
  }

  // ====================================================
  // READ PRODUCT ID
  // ====================================================

  Future<void> readDeviceProductId() async {
    final characteristic = _productIdCharacteristic;

    if (!isConnected || characteristic == null) {
      return;
    }

    setState(() {
      isReadingProductId = true;
      deviceProductId = 'Reading from device...';
    });

    try {
      final response = await _ble.readCharacteristic(characteristic);
      final productId = utf8.decode(response).trim();

      if (!mounted || !isConnected) return;

      setState(() {
        deviceProductId =
            productId.isNotEmpty ? productId : 'Empty response';
        isReadingProductId = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        deviceProductId = 'Read failed';
        isReadingProductId = false;
      });

      showBleError('Could not read Product ID from TOVI: $e');
    }
  }

  // ====================================================
  // SEND COMMAND
  // ====================================================

  Future<bool> sendCommand(String command) async {
    // Offline demo mode: keep the app fully usable while the robot is away.
    // The UI state has already been updated by the calling control; when R1
    // is connected, the same command is sent over the existing BLE service.
    if (!isConnected || _toviCharacteristic == null) {
      return true;
    }

    if (isSending) return false;

    setState(() {
      isSending = true;
    });

    try {
      await _ble.writeCharacteristicWithResponse(
        _toviCharacteristic!,
        value: utf8.encode(command),
      );

      return true;
    } catch (e) {
      showBleError('Could not send command: $e');
      return false;
    } finally {
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  // ====================================================
  // EXPRESSIONS - ALL 26 BLE COMMANDS
  // ====================================================

  Future<void> changeExpression(String value) async {
    const commands = {
      'Neutral': 'EXPR:NEUTRAL',
      'Happy': 'EXPR:HAPPY',
      'Angry': 'EXPR:ANGRY',
      'Sleepy': 'EXPR:SLEEPY',
      'Confused': 'EXPR:CONFUSED',
      'Excited': 'EXPR:EXCITED',
      'Laughing': 'EXPR:LAUGHING',
      'Curious': 'EXPR:CURIOUS',
      'Surprised': 'EXPR:SURPRISED',
      'Mischievous': 'EXPR:MISCHIEVOUS',
      'Shy': 'EXPR:SHY',
      'Bored': 'EXPR:BORED',
      'Proud': 'EXPR:PROUD',
      'Annoyed': 'EXPR:ANNOYED',
      'Shock': 'EXPR:SHOCK',
      'Starstruck': 'EXPR:STARSTRUCK',
      'Suspicious': 'EXPR:SUSPICIOUS',
      'Sad': 'EXPR:SAD',
      'Smug': 'EXPR:SMUG',
      'Innocent': 'EXPR:INNOCENT',
      'Dizzy': 'EXPR:DIZZY',
      'Nervous': 'EXPR:NERVOUS',
      'Wink': 'EXPR:WINK',
      'Love': 'EXPR:LOVE',
      'Scared': 'EXPR:SCARED',
      'Unimpressed': 'EXPR:UNIMPRESSED',
    };

    final command = commands[value];

    if (command == null) {
      showBleError('Unknown expression: $value');
      return;
    }

    setState(() {
      expression = value;
    });

    await sendCommand(command);
  }

  // ====================================================
  // EYE DIRECTION
  // ====================================================

  Future<void> changeDirection(String value) async {
    const commands = {
      'Left': 'EYES:LEFT',
      'Right': 'EYES:RIGHT',
      'Up': 'EYES:UP',
      'Down': 'EYES:DOWN',
      'Center': 'EYES:CENTER',
    };

    setState(() {
      eyeDirection = value;
    });

    final command = commands[value];

    if (command != null) {
      await sendCommand(command);
    }
  }

  // ====================================================
  // PLAYFUL MODE
  // ====================================================

  Future<void> changePlayfulMode(bool value) async {
    final previousValue = playfulMode;

    setState(() {
      playfulMode = value;
    });

    final success = await sendCommand(
      value ? 'MODE:PLAYFUL' : 'MODE:NORMAL',
    );

    if (!success && mounted) {
      setState(() {
        playfulMode = previousValue;
      });
    }
  }

  // ====================================================
  // DISCONNECT
  // ====================================================

  Future<void> disconnectFromTovi() async {
    _scanTimer?.cancel();

    await _scanSubscription?.cancel();
    _scanSubscription = null;

    await _connectionSubscription?.cancel();
    _connectionSubscription = null;

    if (!mounted) return;

    setState(() {
      isConnected = false;
      isBusy = false;
      isSending = false;
      connectionStatus = 'Offline';
      connectedDeviceId = null;
      _toviCharacteristic = null;
      _productIdCharacteristic = null;
      deviceProductId = 'Not connected';
      isReadingProductId = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Disconnected from TOVI R1.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ====================================================
  // BLE HELPERS
  // ====================================================

  void updateConnectionStatus(String value) {
    if (!mounted) return;

    setState(() {
      connectionStatus = value;
      isConnected = false;
      isBusy = false;
      isSending = false;
      connectedDeviceId = null;
      _toviCharacteristic = null;
      _productIdCharacteristic = null;
      deviceProductId = 'Not connected';
      isReadingProductId = false;
    });
  }

  void showBleError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ====================================================
  // NAVIGATION
  // ====================================================

  @override
  Widget build(BuildContext context) {
    final pages = [
      buildHomePage(),
      buildExpressionsPage(),
      buildControlsPage(),
      buildSettingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'TOVI R1',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: IndexedStack(
          index: selectedTab,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: cardColor,
        indicatorColor: accentColor.withValues(alpha: 0.15),
        selectedIndex: selectedTab,
        onDestinationSelected: (index) {
          setState(() {
            selectedTab = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.mood_outlined),
            selectedIcon: Icon(Icons.mood),
            label: 'Face',
          ),
          NavigationDestination(
            icon: Icon(Icons.gamepad_outlined),
            selectedIcon: Icon(Icons.gamepad_rounded),
            label: 'Control',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  // ====================================================
  // HOME PAGE
  // ====================================================

  Widget buildHomePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.smart_toy_rounded,
                  color: accentColor,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'TOVI R1',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.circle,
                      color: isConnected
                          ? accentColor
                          : const Color(0xFFE6B76B),
                      size: 8,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      isConnected ? connectionStatus : 'Demo mode',
                      style: const TextStyle(
                        fontSize: 12,
                        color: secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 35),
          const Text(
            'Your little companion.',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Meet TOVI R1. Always ready for a little fun.',
            style: TextStyle(
              color: secondaryText,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 26),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: 28,
              horizontal: 20,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
            child: Column(
              children: [
                const Row(
                  children: [
                    Text(
                      'ROBOT PREVIEW',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                    Spacer(),
                    Icon(
                      Icons.more_horiz,
                      color: secondaryText,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                RobotFace(expression: expression),
                const SizedBox(height: 22),
                Text(
                  expression,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'TOVI is looking good today',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.bluetooth,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bluetooth connection',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        isConnected
                            ? 'Your R1 is connected'
                            : 'Your R1 is not connected',
                        style: const TextStyle(
                          color: secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: isBusy ? null : connectToTovi,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: bgColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    isBusy
                        ? 'Please wait'
                        : isConnected
                            ? 'Disconnect'
                            : 'Connect',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          sectionHeading('Quick expressions'),
          const SizedBox(height: 15),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              expressionChip('Happy', '😊'),
              expressionChip('Angry', '😠'),
              expressionChip('Sleepy', '😴'),
              expressionChip('Surprised', '😮'),
              expressionChip('Wink', '😉'),
              expressionChip('Love', '🥰'),
            ],
          ),
          const SizedBox(height: 30),
          sectionHeading('Quick controls'),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: quickCard(
                  Icons.face_retouching_natural,
                  'Expressions',
                  'Change R1\'s face',
                  () => setState(() => selectedTab = 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: quickCard(
                  Icons.gamepad_outlined,
                  'Controls',
                  'Move the eyes',
                  () => setState(() => selectedTab = 2),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================
  // EXPRESSIONS PAGE
  // ====================================================

  Widget buildExpressionsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pageTitle('Expressions', 'Give R1 a personality.'),
          const SizedBox(height: 28),
          Center(child: RobotFace(expression: expression)),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Current expression: $expression',
              style: const TextStyle(
                color: accentColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              isConnected
                  ? 'Connected - expression commands enabled'
                  : 'Demo mode — expressions update here; connect R1 to control the robot.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: secondaryText,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            'EXPRESSION COLLECTION',
            style: TextStyle(
              color: secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.7,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select an expression to display it on your TOVI R1.',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 15),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: toviExpressions.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.35,
            ),
            itemBuilder: (context, index) {
              final item = toviExpressions[index];
              final selected = expression == item.name;

              return GestureDetector(
                onTap: () => changeExpression(item.name),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  decoration: BoxDecoration(
                    color: selected
                        ? accentColor.withValues(alpha: 0.12)
                        : cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selected
                          ? accentColor
                          : Colors.white.withValues(alpha: 0.04),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.emoji,
                          style: const TextStyle(fontSize: 31),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          item.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? accentColor
                                : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Icon(
                Icons.bluetooth_connected,
                color: accentColor,
                size: 15,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'All 26 expressions have Bluetooth commands in the updated firmware.',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ====================================================
  // CONTROLS PAGE
  // ====================================================

  Widget buildControlsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pageTitle('Controls', 'A little control at your fingertips.'),
          const SizedBox(height: 35),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              children: [
                const Text(
                  'EYE DIRECTION',
                  style: TextStyle(
                    fontSize: 11,
                    color: secondaryText,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 12),
                RobotFace(expression: expression),
                const SizedBox(height: 12),
                Text(
                  eyeDirection,
                  style: const TextStyle(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    directionButton(
                      Icons.keyboard_arrow_left,
                      'Left',
                    ),
                    const SizedBox(width: 15),
                    directionButton(
                      Icons.keyboard_arrow_up,
                      'Up',
                    ),
                    const SizedBox(width: 15),
                    directionButton(
                      Icons.keyboard_arrow_right,
                      'Right',
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                directionButton(
                  Icons.keyboard_arrow_down,
                  'Down',
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: () => changeDirection('Center'),
                  icon: const Icon(Icons.center_focus_strong),
                  label: const Text('Center eyes'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accentColor,
                    side: const BorderSide(color: accentColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: accentColor),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Demo mode lets you try eye directions here. Connect R1 to send the same controls to your robot.',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // SETTINGS PAGE
  // ====================================================

  Widget buildSettingsPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          pageTitle('Settings', 'Make R1 feel more like R1.'),
          const SizedBox(height: 30),
          sectionHeading('Personality'),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: accentColor,
                  size: 23,
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Playful mode',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'More fun and expressive behaviour',
                        style: TextStyle(
                          color: secondaryText,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: playfulMode,
                  activeThumbColor: accentColor,
                  onChanged: changePlayfulMode,
                ),
              ],
            ),
          ),
          firmwareFeatureTile(
            Icons.motion_photos_on_outlined,
            'Motion reactions',
            'R1 reacts to movement and gestures using its onboard motion sensor.',
          ),
          firmwareFeatureTile(
            Icons.face_retouching_natural,
            'Automatic expressions',
            'R1 can perform automatic expression sequences and return to neutral.',
          ),
          firmwareFeatureTile(
            Icons.remove_red_eye_outlined,
            'Natural blinking',
            'R1 uses its own blinking animation. The app preview also blinks independently.',
          ),
          firmwareFeatureTile(
            Icons.vibration,
            'Natural eye movement',
            'Eye movement and small expression-change movements are handled by R1.',
          ),
          const SizedBox(height: 28),
          sectionHeading('Product information'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TOVI R1',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Smart Desktop Companion',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(color: cardLight),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Device Product ID:',
                      style: TextStyle(
                        color: secondaryText,
                        fontSize: 12,
                      ),
                    ),
                    const Spacer(),
                    if (isReadingProductId)
                      const SizedBox(
                        height: 13,
                        width: 13,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accentColor,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  deviceProductId,
                  style: const TextStyle(
                    color: accentColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 14),
                if (isConnected)
                  OutlinedButton.icon(
                    onPressed: isReadingProductId
                        ? null
                        : readDeviceProductId,
                    icon: const Icon(Icons.refresh, size: 17),
                    label: const Text('Read Product ID again'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: accentColor,
                      side: const BorderSide(color: accentColor),
                    ),
                  )
                else
                  const Text(
                    'Connect to your robot to read its actual Product ID.',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 11,
                    ),
                  ),
                const SizedBox(height: 10),
                const Text(
                  'App version 1.1.0',
                  style: TextStyle(
                    color: secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================
  // REUSABLE COMPONENTS
  // ====================================================

  Widget pageTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          subtitle,
          style: const TextStyle(
            color: secondaryText,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget sectionHeading(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget expressionChip(String name, String emoji) {
    final selected = expression == name;

    return GestureDetector(
      onTap: () => changeExpression(name),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.13)
              : cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? accentColor
                : Colors.white.withValues(alpha: 0.04),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(
              name,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: selected ? accentColor : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget quickCard(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 25),
            const SizedBox(height: 17),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              subtitle,
              style: const TextStyle(
                color: secondaryText,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget directionButton(IconData icon, String direction) {
    return GestureDetector(
      onTap: () => changeDirection(direction),
      child: Container(
        height: 53,
        width: 65,
        decoration: BoxDecoration(
          color: eyeDirection == direction
              ? accentColor.withValues(alpha: 0.16)
              : cardLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: eyeDirection == direction
                ? accentColor
                : Colors.transparent,
          ),
        ),
        child: Icon(icon, color: accentColor, size: 30),
      ),
    );
  }

  Widget firmwareFeatureTile(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: accentColor, size: 23),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: secondaryText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.check_circle_outline,
            color: accentColor,
            size: 19,
          ),
        ],
      ),
    );
  }
}

// ======================================================
// ROBOT FACE PREVIEW WITH NATURAL BLINKING
// ======================================================

class RobotFace extends StatefulWidget {
  final String expression;

  const RobotFace({
    super.key,
    required this.expression,
  });

  @override
  State<RobotFace> createState() => _RobotFaceState();
}

class _RobotFaceState extends State<RobotFace> {
  final Random _random = Random();

  Timer? _blinkTimer;
  Timer? _blinkDurationTimer;

  bool _isBlinking = false;

  @override
  void initState() {
    super.initState();
    _scheduleBlink();
  }

  @override
  void didUpdateWidget(covariant RobotFace oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.expression != widget.expression) {
      if (_random.nextInt(3) == 0) {
        _blinkTimer?.cancel();
        _blinkTimer = Timer(
          const Duration(milliseconds: 450),
          _performBlink,
        );
      }
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _blinkDurationTimer?.cancel();
    super.dispose();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();

    final seconds = 3 + _random.nextInt(5);

    _blinkTimer = Timer(
      Duration(seconds: seconds),
      _performBlink,
    );
  }

  void _performBlink() {
    if (!mounted || _isBlinking) return;

    setState(() {
      _isBlinking = true;
    });

    _blinkDurationTimer?.cancel();

    _blinkDurationTimer = Timer(
      const Duration(milliseconds: 145),
      () {
        if (!mounted) return;

        setState(() {
          _isBlinking = false;
        });

        _scheduleBlink();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 165,
      width: 240,
      decoration: BoxDecoration(
        color: const Color(0xFF080D0B),
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.15),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.04),
            blurRadius: 25,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _buildFace(),
        ),
      ),
    );
  }

  Widget _buildFace() {
    final name = widget.expression;

    final isSleepy = name == 'Sleepy';
    final isSurprised = name == 'Surprised' || name == 'Shock';
    final isWink = name == 'Wink';
    final isLove = name == 'Love';
    final isScared = name == 'Scared' || name == 'Nervous';
    final isDizzy = name == 'Dizzy';
    final isAngry = name == 'Angry' || name == 'Annoyed';
    final isSad = name == 'Sad';
    final isBored = name == 'Bored' || name == 'Unimpressed';
    final isSuspicious = name == 'Suspicious';
    final isLaughing = name == 'Laughing';
    final isSmug = name == 'Smug' || name == 'Mischievous';
    final isExcited = name == 'Excited' ||
        name == 'Starstruck' ||
        name == 'Proud';

    double eyeHeight = 28;
    double eyeWidth = 40;

    if (isSleepy) eyeHeight = 10;
    if (isSurprised || isScared || isExcited) {
      eyeHeight = 35;
      eyeWidth = 35;
    }
    if (isBored) eyeHeight = 17;
    if (isDizzy) eyeHeight = 24;

    if (_isBlinking) {
      eyeHeight = 2;
    }

    return Column(
      key: ValueKey(name),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildEye(
              eyeWidth,
              eyeHeight,
              left: true,
              wink: isWink,
              angry: isAngry,
              suspicious: isSuspicious,
            ),
            const SizedBox(width: 36),
            buildEye(
              eyeWidth,
              eyeHeight,
              left: false,
              wink: false,
              angry: isAngry,
              suspicious: isSuspicious,
            ),
          ],
        ),
        const SizedBox(height: 22),
        buildMouth(
          sleepy: isSleepy,
          surprised: isSurprised,
          happy: name == 'Happy' || isLaughing || isExcited,
          sad: isSad,
          love: isLove,
          laughing: isLaughing,
          dizzy: isDizzy,
          innocent: name == 'Innocent' || name == 'Shy',
          smug: isSmug,
        ),
      ],
    );
  }

  Widget buildEye(
    double width,
    double height, {
    required bool left,
    required bool wink,
    required bool angry,
    required bool suspicious,
  }) {
    final closed = _isBlinking || (wink && left);

    if (widget.expression == 'Love') {
      return Icon(
        Icons.favorite_rounded,
        color: accentColor,
        size: 31,
      );
    }

    if (widget.expression == 'Dizzy') {
      return Icon(
        Icons.close_rounded,
        color: accentColor,
        size: 34,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: width,
      height: closed ? 3 : height,
      decoration: BoxDecoration(
        color: accentColor,
        borderRadius: BorderRadius.circular(
          angry ? 5 : suspicious ? 7 : 12,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withValues(alpha: 0.22),
            blurRadius: 12,
          ),
        ],
      ),
      transform: Matrix4.rotationZ(
        angry
            ? (left ? -0.20 : 0.20)
            : suspicious
                ? (left ? 0.12 : -0.12)
                : 0,
      ),
    );
  }

  Widget buildMouth({
    required bool sleepy,
    required bool surprised,
    required bool happy,
    required bool sad,
    required bool love,
    required bool laughing,
    required bool dizzy,
    required bool innocent,
    required bool smug,
  }) {
    if (_isBlinking) {
      return Container(
        width: 23,
        height: 3,
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(10),
        ),
      );
    }

    if (sleepy || dizzy) {
      return Container(
        width: 25,
        height: 3,
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(10),
        ),
      );
    }

    if (surprised) {
      return Container(
        height: 17,
        width: 13,
        decoration: BoxDecoration(
          border: Border.all(color: accentColor, width: 3),
          shape: BoxShape.circle,
        ),
      );
    }

    if (love) {
      return const Icon(
        Icons.favorite_rounded,
        color: accentColor,
        size: 19,
      );
    }

    if (laughing) {
      return Container(
        height: 15,
        width: 29,
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(5),
        ),
      );
    }

    if (sad || innocent) {
      return Container(
        width: 29,
        height: 10,
        decoration: BoxDecoration(
          border: const Border(
            top: BorderSide(color: accentColor, width: 3),
          ),
          borderRadius: BorderRadius.circular(15),
        ),
      );
    }

    return Container(
      width: happy ? 34 : smug ? 25 : 23,
      height: 12,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: accentColor,
            width: 3,
          ),
        ),
        borderRadius: BorderRadius.circular(15),
      ),
    );
  }
}
