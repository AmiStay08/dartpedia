import 'dart:io';
import 'package:args/command_runner.dart';

const version = '0.0.1';

class HelpCommand extends Command<void> {
  @override
  final String name = 'help';

  @override
  final String description = 'Show CLI help information.';

  @override
  Future<void> run() async {
    runner?.printUsage();
  }
}

Future<void> main(List<String> arguments) async {
  var commandRunner = CommandRunner('dartpedia', 'Dartpedia CLI')
    ..argParser.addFlag(
      'verbose',
      abbr: 'v',
      help: 'Enable verbose output',
      defaultsTo: false,
    )
    ..addCommand(HelpCommand());

  try {
    await commandRunner.run(arguments);
  } catch (error, stack) {
    stderr.writeln(error);
    stderr.writeln(stack);
    exitCode = 1;
  }
}

