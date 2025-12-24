import 'package:flutter/material.dart';
import 'services/fcm_service.dart';

class AppStart extends StatefulWidget {
  final Widget child;
  const AppStart({super.key, required this.child});

  @override
  State<AppStart> createState() => _AppStartState();
}

class _AppStartState extends State<AppStart> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await FcmService().init();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
