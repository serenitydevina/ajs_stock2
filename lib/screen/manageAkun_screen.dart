import 'package:flutter/material.dart';

class ManageakunScreen extends StatefulWidget {
  const ManageakunScreen({super.key});

  @override
  State<ManageakunScreen> createState() => _ManageakunScreenState();
}

class _ManageakunScreenState extends State<ManageakunScreen>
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