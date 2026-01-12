
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final MobileScannerController _controller = MobileScannerController();

  String _barcode = "";

  void _setBarcode(String barcode) {
    setState(() {
      _barcode = barcode;
    });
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
            ElevatedButton(
              onPressed: (){},
              child: Text("Send to computer"),
            ),
          ],
        ),
      ),
    );
  }
}
