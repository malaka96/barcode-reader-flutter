import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:usb_serial/usb_serial.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MobileScannerController _controller = MobileScannerController();
  UsbPort? _port;

  String _barcode = "";

  Future<void> connectToDevice() async {
    List<UsbDevice> devices = await UsbSerial.listDevices();
    if (devices.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("No USB devices found")));
      return;
    }

    // pick the first device
    _port = await devices.first.create();
    bool openResult = await _port!.open();
    if (!openResult) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to open port")));
      return;
    }

    await _port!.setDTR(true);
    await _port!.setRTS(true);
    await _port!.setPortParameters(
      9600,
      UsbPort.DATABITS_8,
      UsbPort.STOPBITS_1,
      UsbPort.PARITY_NONE,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Connected to USB device")));
  }

  Future<void> sendBarcode(String barcode) async {
    if (_port != null) {
      Uint8List bytes = Uint8List.fromList(utf8.encode(barcode));
      await _port!.write(bytes);
    }
  }

  void _setBarcode(String barcode) {
    setState(() {
      _barcode = barcode;
    });
  }

  @override
  void initState() {
    super.initState();
    connectToDevice();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Home page")),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.7,
              height: 100,
              child: MobileScanner(
                controller: _controller,
                onDetect: (BarcodeCapture capture) {
                  final List<Barcode> barcodes = capture.barcodes;
                  for (final barcode in barcodes) {
                    if (barcode.rawValue != null) {
                      _setBarcode(barcode.rawValue!);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("No barcode found")),
                      );
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 10),
            Text(_barcode),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: () {}, child: Text("Send to computer")),
          ],
        ),
      ),
    );
  }
}
