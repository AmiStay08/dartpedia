import 'dart:async';

import 'package:command_runner/command_runner.dart';

class HelpCommand extends Command {
  HelpCommand() {
    addFlag(
      'verbose',
      abbr: 'v',
      help: 'When true, this command will print each command and its options.',
    );
    addOption(
      'command',
      abbr: 'c',
      help:
          "When a command is passed as an argument, prints only that command's verbose usage.",
    );
  }

  @override
  String get name => 'help';

  @override
  String get description => 'Prints usage information to the command line.';

  @override
  String? get help => 'Prints this usage information';

  @override
  FutureOr<String> run(ArgResults args) async {
    final buffer = StringBuffer();

    print(generateHelp(runner));
    buffer.writeln(generateHelp(runner));

    if ((args as dynamic)['verbose'] == true) {
      for (var cmd in runner.commands) {
        buffer.write(_renderCommandVerbose(cmd));
      }

      return buffer.toString();
    }

    final commandName = (args as dynamic)['command'] as String?;
    if (commandName != null && commandName.isNotEmpty) {
      final cmd = runner.commands.firstWhere(
        (command) => command.name == commandName,
        orElse: () {
          throw ArgumentError('Input "$commandName" is not a known command.');
        },
      );

      return _renderCommandVerbose(cmd);
    }

    // Verbose is false and no arg was passed in, so print basic usage.
    for (var command in runner.commands) {
      buffer.writeln(command.usage);
    }

    return buffer.toString();
  }
}

String _renderCommandVerbose(Command cmd) {
  final indent = ' ' * 10;
  final buffer = StringBuffer();
  buffer.writeln(cmd.usage.instructionText); //abbr, name: description
  buffer.writeln('$indent ${cmd.help}');
  if (cmd.valueHelp != null) {
    buffer.writeln(
      '$indent [Argument] Required? ${cmd.requiresArgument}, Type: ${cmd.valueHelp}, Default: ${cmd.defaultValue ?? 'none'}',
    );
  }
  buffer.writeln('$indent Options:');
  for (var option in cmd.options) {
    buffer.writeln('$indent ${option.usage}');
  }
  return buffer.toString();
}

String generateHelp(CommandRunner runner) {
  final buffer = StringBuffer();

  buffer.writeln('Comando: ${runner.executableName}');
  buffer.writeln('Descrizione:');
  buffer.writeln('\nComandi disponibili:');

  for (var cmd in runner.commands) {
    buffer.writeln('  ${cmd.name}  -  ${cmd.description}');
  }

  return buffer.toString();
}

extension _CommandRunnerExecutableName on CommandRunner {
  String get executableName => runtimeType.toString();
}
