library;

import 'dart:async';

export 'command_runner_base.dart';

class CommandRunner {
  CommandRunner({this.onOutput, this.onError});

  FutureOr<void> Function(String)? onOutput;

  FutureOr<void> Function(Object)? onError;

  Future<void> run(List<String> input) async {
    try {
      if (input.isEmpty) return;

      final command = input.first;
      final args = input.length > 1 ? input.sublist(1) : <String>[];

      final output = 'Executed command "$command" with args: ${args.join(' ')}';

      if (onOutput != null) {
        await onOutput!(output);
      } else {
        print(output);
      }
    } catch (exception) {
      if (onError != null) {
        onError!(exception);
      } else {
        rethrow;
      }
    }
  }
}