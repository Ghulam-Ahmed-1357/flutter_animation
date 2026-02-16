import 'package:flutter/material.dart';

/// Model for one folder in the tree
class FolderNode {
  FolderNode({String? name})
    : controller = TextEditingController(text: name ?? '');

  final TextEditingController controller;
  final List<FolderNode> children = [];

  String get name => controller.text;

  Map<String, dynamic> toJson() => {
    'name': name,
    if (children.isNotEmpty)
      'children': children.map((e) => e.toJson()).toList(),
  };

  void dispose() {
    controller.dispose();
    for (final c in children) {
      c.dispose();
    }
  }
}

class FolderStructurePage extends StatefulWidget {
  const FolderStructurePage({super.key});

  @override
  State<FolderStructurePage> createState() => _FolderStructurePageState();
}

class _FolderStructurePageState extends State<FolderStructurePage> {
  // initially "null" structure → just an empty list
  final List<FolderNode> _roots = [];

  @override
  void dispose() {
    for (final r in _roots) {
      r.dispose();
    }
    super.dispose();
  }

  // ---------- actions ----------
  void _addRootFolder() {
    setState(() => _roots.add(FolderNode()));
  }

  void _addChildFolder(FolderNode parent) {
    setState(() => parent.children.add(FolderNode()));
  }

  void _removeNode(FolderNode node, {FolderNode? parent}) {
    setState(() {
      if (parent == null) {
        _roots.remove(node);
      } else {
        parent.children.remove(node);
      }
      node.dispose();
    });
  }

  // void _showStructure() {
  //   final json = _roots.map((e) => e.toJson()).toList();
  //   showDialog(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       title: const Text('Current structure'),
  //       content: SingleChildScrollView(
  //         child: Text(const JsonEncoder.withIndent('  ').convert(json)),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Close'),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  void _showStructure() {
    if (_roots.isEmpty) {
      // nothing to show
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: const [
              Icon(Icons.folder_open, color: Colors.blue),
              SizedBox(width: 8),
              Text(
                'Folder Structure',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SizedBox(
            width: MediaQuery.of(context).size.width * 0.8,
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xfff7f8fb),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _roots
                      .map((root) => _buildPreviewNode(root, 0))
                      .toList(),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPreviewNode(FolderNode node, int level) {
    const double indentPerLevel = 12;

    return Padding(
      padding: EdgeInsets.only(left: level * indentPerLevel, top: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // folder icon + name
            Row(
              children: [
                const Icon(Icons.folder, color: Colors.amber),
                const SizedBox(width: 6),
                Text(
                  node.name.isEmpty ? '(unnamed folder)' : node.name,
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),

            // children inside a nested rounded container (like your screenshot)
            if (node.children.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 4),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: node.children
                          .map((child) => _buildPreviewNode(child, level + 1))
                          .toList(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ---------- UI for one node ----------
  Widget _buildNode(FolderNode node, int level, {FolderNode? parent}) {
    const double indentPerLevel = 15; // this is the left padding for children

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: indentPerLevel * level, top: 8),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xfff7f8fb),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      controller: node.controller,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Folder name is requred';
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        hintText: level == 0
                            ? 'Root Folder Name'
                            : 'Folder Name',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.create_new_folder_outlined),
                    onPressed: () => _addChildFolder(node),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => _removeNode(node, parent: parent),
                  ),
                ],
              ),
            ),
          ),

          // children of this node (recursive)
          ...node.children
              .map((child) => _buildNode(child, level + 1, parent: node))
              .toList(),
        ],
      ),
    );
  }

  // ---------- page ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Document Folder Structure')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header with buttons
            Text(
              'Document Folder Structure',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            OutlinedButton(
              onPressed: _addRootFolder,
              child: const Text('Add Root Folder'),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: _showStructure,
              child: const Text('Show Structure'),
            ),
            const SizedBox(height: 16),

            // Folder list
            Expanded(
              child: ListView(
                children: _roots.map((r) => _buildNode(r, 0)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
