import 'core/di/service_locator.dart';
import 'core/api/token_manager.dart';
import 'views/console_view.dart';

void main() async {
  init();
  await sl<TokenManager>().loadTokens();
  sl<ConsoleView>().start();
}