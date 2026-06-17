import 'package:args/command_runner.dart';
import 'package:logging/logging.dart';

void main(List<String> arguments) async {
  final errorLogger = Logger('errors');

  final app = CommandRunner(
    'cliapp',
    'Applicazione CLI semplice e stabile',
  );

  app.addCommand(SearchCommand(logger: errorLogger));

  try {
    await app.run(arguments);
  } catch (e, stack) {
    errorLogger.severe('[Error] $e\n$stack');
  }
}

class SearchCommand extends Command {
  final dynamic logger;

  SearchCommand({required this.logger});

  @override
  String get description => 'Search for an article on the command line.';

  @override
  String get name => 'search';

  @override
  Future<void> run() async {
    logger.info('Search command executed.');
  }
}
