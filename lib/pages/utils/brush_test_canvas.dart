// lib/pages/utils/brush_test_canvas.dart → VERSIÓN FINAL COMPATIBLE CON ROUTES
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';

class BrushTestCanvas extends StatefulWidget {
  final double? strokeWidth;
  final Color? color;
  final String? productName;

  const BrushTestCanvas({
    super.key,
    this.strokeWidth,
    this.color,
    this.productName,
  });

  @override
  State<BrushTestCanvas> createState() => _BrushTestCanvasState();
}

class _BrushTestCanvasState extends State<BrushTestCanvas> {
  late SignatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: widget.strokeWidth ?? 8.0,
      penColor: widget.color ?? Colors.black,
      exportBackgroundColor: Colors.white,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String title = widget.productName ?? "Prueba de Pinceles";
    final double grosor = widget.strokeWidth ?? 8.0;
    final Color color = widget.color ?? Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: Text("Probando: $title"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.cleaning_services_outlined),
            tooltip: "Limpiar",
            onPressed: () => _controller.clear(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.white,
              child: Signature(
                controller: _controller,
                backgroundColor: Colors.white,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.grey[50],
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.brush, color: color, size: 40),
                    const SizedBox(width: 16),
                    Text(
                      title,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  "Grosor: ${grosor.toStringAsFixed(1)} px",
                  style: const TextStyle(fontSize: 18, color: Colors.deepPurple),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}