// Requires: args package in pubspec.yaml
// Add to pubspec.yaml:
//   dependencies:
//     args: ^2.4.0

import 'dart:async';

// ignore: depend_on_referenced_packages
import 'package:args/command_runner.dart';

class PrettyEcho extends Command<String> {
  @override
  final name = 'pretty';

  @override
  final description = 'Prints the provided text in a pretty way';

  @override
  FutureOr<String>? run() {
    if (argResults!.rest.isEmpty) {
      print('Nessun testo da stampare');
      return null;
    }

    final text = argResults!.rest.join(' ');
    print('>>> $text <<<');
    return text;
  }
}

void main(List<String> arguments) async {
  final runner = CommandRunner<String>(
    'echo',
    'Example command runner',
  );

  runner.addCommand(PrettyEcho());

  await runner.run(arguments);
}
