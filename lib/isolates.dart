import 'dart:isolate';

class IsolatedTesting {
  Future<void> heavyTask(
    SendPort sendPort,
  ) async {
    int sum = 0;
    for (var i = 0; i < 1000000000; i++) {
      sum += i;
    }
    sendPort.send(sum);
  }

  Future<void> runHeavyTask() async {
    ReceivePort receivePort = ReceivePort();
    await Isolate.spawn(heavyTask, receivePort.sendPort);

    receivePort.listen(
      (message) {
        print("Log Here: $message");
        receivePort.close();
      },
    );
  }
}

void main() {
  IsolatedTesting isolatedTesting = IsolatedTesting();
  isolatedTesting.runHeavyTask();
}
