import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  Future<void> initEnvironment() async {
    print('🚀 ~ file: env_config.dart ~ line: 5 ~ TM_FUNCTION: ');
    await dotenv.load(fileName: '.env');
    print('🚀 ~ file: env_config.dart ~ line: 7 ~ TM_FUNCTION: ');
  }

  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  static String get firebaseApiKey => dotenv.env['FIREBASE_API_KEY'] ?? '';
}
