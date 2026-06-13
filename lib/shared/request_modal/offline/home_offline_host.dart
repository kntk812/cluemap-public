import 'dart:async' show unawaited;
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:cluemap/shared/request_modal/offline/show_offline_modal.dart';

/// 起動時にオフライン状態なら通知モーダルを一度表示する。
class HomeOfflineHost extends StatefulWidget {
  const HomeOfflineHost({super.key});

  @override
  State<HomeOfflineHost> createState() => _HomeOfflineHostState();
}

class _HomeOfflineHostState extends State<HomeOfflineHost>
    with WidgetsBindingObserver {
  bool _didCheckAtStartup = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_maybeShowOfflineModal());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_maybeShowOfflineModal());
    }
  }

  Future<void> _maybeShowOfflineModal() async {
    if (!mounted) return;
    if (_didCheckAtStartup && ModalRoute.of(context)?.isCurrent != true) return;
    if (!await _isOffline()) return;
    _didCheckAtStartup = true;
    if (!mounted) return;
    await showOfflineModal(context);
  }

  Future<bool> _isOffline() async {
    try {
      final result = await InternetAddress.lookup('example.com');
      if (result.isEmpty) return true;
      return result.first.rawAddress.isEmpty;
    } on SocketException {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
