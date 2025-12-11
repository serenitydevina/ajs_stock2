import 'package:flutter/material.dart';

class ManageAkunScreen extends StatefulWidget {
  const ManageAkunScreen({super.key});

  @override
  State<ManageAkunScreen> createState() => _ManageakunScreenState();
}

class _ManageakunScreenState extends State<ManageAkunScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}