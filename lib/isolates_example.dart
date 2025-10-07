import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class RepoScreen extends StatefulWidget {
  const RepoScreen({super.key});

  @override
  State<RepoScreen> createState() => _RepoScreenState();
}

class _RepoScreenState extends State<RepoScreen> {
  late AppLifecycleListener _lifecycleListener;
  late AppLifecycleState? _appLifecycleState;
  final List<String> _states = <String>[];

  @override
  void initState() {
    super.initState();
    _appLifecycleState = SchedulerBinding.instance.lifecycleState;
    _lifecycleListener = AppLifecycleListener();
    if (_appLifecycleState != null) {
      _states.add(_appLifecycleState!.name);
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  final receivePort = ReceivePort();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("$_states exaple"),
      ),
      body: SizedBox(
        width: MediaQuery.of(context).size.width,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: CircularProgressIndicator(),
            ),
            ElevatedButton(
              onPressed: () async {
                await Isolate.spawn(
                    executeExpensiveOperation, receivePort.sendPort);
                receivePort.listen((message) {});
              },
              child: const Text("Execute operation"),
            )
          ],
        ),
      ),
    );
  }

  void executeExpensiveOperation(SendPort sendPort) {
    debugPrint("Started");
    int count = 0;
    for (int i = 0; i < 1000000; i++) {
      count++;
    }
    debugPrint("Ended $count");

    sendPort.send(count);
  }
}
