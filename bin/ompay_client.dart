import 'package:ompay_client/core/di/service_locator.dart';
import 'package:ompay_client/core/api/token_manager.dart';
import 'package:ompay_client/views/console_view.dart';

void main(List<String> arguments) async {
  try {
    init();
    await sl<TokenManager>().loadTokens();
    await sl<ConsoleView>().start();
  } catch (e) {
    print('Unhandled error: $e');
  }
}
