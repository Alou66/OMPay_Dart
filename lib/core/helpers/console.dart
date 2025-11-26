import 'dart:io';
import 'dart:async';

class Console {
  // Codes ANSI pour les couleurs
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _blue = '\x1B[34m';
  static const String _cyan = '\x1B[36m';

  /// Affiche un titre encadré
  static void title(String message) {
    final line = '=' * (message.length + 4);
    print(_cyan + line + _reset);
    print(_cyan + '  $message  ' + _reset);
    print(_cyan + line + _reset);
    print('');
  }

  /// Affiche un message d'erreur en rouge
  static void error(String message) {
    print(_red + '❌ Erreur : $message' + _reset);
  }

  /// Affiche un message de succès en vert
  static void success(String message) {
    print(_green + '✅ $message' + _reset);
  }

  /// Affiche un message d'information en bleu
  static void info(String message) {
    print(_blue + 'ℹ️  $message' + _reset);
  }

  /// Affiche un avertissement en jaune
  static void warning(String message) {
    print(_yellow + '⚠️  $message' + _reset);
  }

  /// Affiche un menu avec options numérotées
  static void menu(String title, List<String> options) {
    print('');
    print(_cyan + '=== $title ===' + _reset);
    for (int i = 0; i < options.length; i++) {
      print('${i + 1}. ${options[i]}');
    }
    print('');
  }

  /// Affiche un spinner de chargement pendant une opération async
  static Future<T> withLoader<T>(String message, Future<T> Function() operation) async {
    final completer = Completer<T>();
    const spinner = ['⠋', '⠙', '⠹', '⠸', '⠼', '⠴', '⠦', '⠧', '⠇', '⠏'];
    int spinnerIndex = 0;

    // Démarre le spinner
    final timer = Timer.periodic(Duration(milliseconds: 100), (timer) {
      stdout.write('\r$_yellow$spinner[spinnerIndex] $message$_reset');
      spinnerIndex = (spinnerIndex + 1) % spinner.length;
    });

    try {
      final result = await operation();
      completer.complete(result);
    } catch (e) {
      completer.completeError(e);
    } finally {
      timer.cancel();
      stdout.write('\r${' ' * (message.length + 2)}\r'); // Efface la ligne
    }

    return completer.future;
  }

  /// Attend que l'utilisateur appuie sur Entrée
  static void wait() {
    print('');
    print(_yellow + 'Appuyez sur Entrée pour continuer...' + _reset);
    stdin.readLineSync();
  }

  /// Efface l'écran console
  static void clear() {
    print('\x1B[2J\x1B[0;0H');
  }

  /// Affiche une séparation
  static void separator() {
    print(_cyan + '-' * 50 + _reset);
  }
}