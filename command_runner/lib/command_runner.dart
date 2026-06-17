/// A simple command runner to handle command-line arguments.
///
/// More extensive documentation for this library goes here.
library;

import 'dart:async';
import 'dart:collection';
import 'src/arguments.dart';

export 'src/arguments.dart';
export 'src/command_runner_base.dart';
export 'src/help_command.dart';
export 'src/exceptions.dart';
export 'src/console.dart';

class CommandRunner {
  CommandRunner({this.onError});

    // Use dynamic for command values until the `Command` type is available.
    final Map<String, dynamic> _commands = <String, dynamic>{};

    UnmodifiableSetView<dynamic> get commands =>
      UnmodifiableSetView<dynamic>(<dynamic>{..._commands.values});

  // Define the onError property.
  FutureOr<void> Function(Object)? onError;
  
  Future<void> run(List<String> input) async {
    try {
      final ArgResults results = parse(input);
      if (results.command != null) {
        Object? output = await results.command!.run(results);
        print(output.toString());
      }
    } on Exception catch (exception) {
      if (onError != null) {
        onError!(exception);
      } else {
        rethrow;
      }
    }
  }

ArgResults parse(List<String> input) {
  ArgResults results = ArgResults();
  if (input.isEmpty) return results;

  // Throw an exception if the command is not recognized.
  if (_commands.containsKey(input.first)) {
    results.command = _commands[input.first];
    input = input.sublist(1);
  } else {
    throw ArgumentError('The first word of input must be a command.');
  }

  // Throw an exception if multiple commands are provided.
  if (results.command != null &&
      input.isNotEmpty &&
      _commands.containsKey(input.first)) {
    throw ArgumentError(
      'Input can only contain one command. Got ${input.first} and ${results.command!.name}',
    );
  }

  // Section: Handle options, including flags.
  Map<Option, Object?> inputOptions = {};
  int i = 0;
  while (i < input.length) {
    if (input[i].startsWith('-')) {
      var base = _removeDash(input[i]);
      // Throw an exception if an option is not recognized for the given command.
      var option = results.command!.options.firstWhere(
        (option) => option.name == base || option.abbr == base,
        orElse: () {
          throw ArgumentError('Unknown option ${input[i]}');
        },
      );

      if (option.type == OptionType.flag) {
        inputOptions[option] = true;
        i++;
        continue;
      }

      if (option.type == OptionType.option) {
        // Throw an exception if an option requires an argument but none is given.
        if (i + 1 >= input.length) {
          throw ArgumentError('Option ${option.name} requires an argument');
        }
        if (input[i + 1].startsWith('-')) {
          throw ArgumentError(
            'Option ${option.name} requires an argument, but got another option ${input[i + 1]}',
          );
        }
        var arg = input[i + 1];
        inputOptions[option] = arg;
        i++;
      }
    } else {
      // Throw an exception if more than one positional argument is provided.
      if (results.commandArg != null && results.commandArg!.isNotEmpty) {
        throw ArgumentError('Commands can only have up to one argument.');
      }
      results.commandArg = input[i];
    }
    i++;
  }
  results.options = inputOptions;

  return results;
}

String _removeDash(String input) {
  if (input.startsWith('--')) {
    return input.substring(2);
  }
  if (input.startsWith('-')) {
    return input.substring(1);
  }
  return input;
}

}
