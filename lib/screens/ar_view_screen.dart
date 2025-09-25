import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:flutter/material.dart';
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:vector_math/vector_math_64.dart' as vector;

class ArViewScreen extends StatefulWidget {
  const ArViewScreen({super.key});

  @override
  State<ArViewScreen> createState() => _ArViewScreenState();
}

class _ArViewScreenState extends State<ArViewScreen> {
  late ARSessionManager arSessionManager;
  late ARObjectManager arObjectManager;
  String? modelPath;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get model path from arguments
    modelPath = ModalRoute.of(context)?.settings.arguments as String?;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AR Furniture Viewer")),
      body: ARView(onARViewCreated: onARViewCreated),
      floatingActionButton: modelPath != null
          ? FloatingActionButton(
        child: const Icon(Icons.view_in_ar),
        onPressed: () => _addObject(modelPath!),
      )
          : null,
    );
  }

  void onARViewCreated(ARSessionManager sessionManager,
      ARObjectManager objectManager,
      ARAnchorManager anchorManager,
      ARLocationManager locationManager) {
    arSessionManager = sessionManager;
    arObjectManager = objectManager;
    arSessionManager.onInitialize(showPlanes: true, showWorldOrigin: true);
    arObjectManager.onInitialize();
  }

  Future<void> _addObject(String path) async {
    final newNode = ARNode(
      type: NodeType.localGLTF2,
      uri: path,
      scale: vector.Vector3(0.5, 0.5, 0.5),
      position: vector.Vector3(0.0, 0.0, -1.0),
    );
    await arObjectManager.addNode(newNode);
  }
}
