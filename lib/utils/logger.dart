import 'package:logger/logger.dart';

final Logger logger = Logger();

void infoLog(String event) {
  logger.i(event, stackTrace: StackTrace.current);
}

void errorLog(String message, StackTrace stackTrace) {
  logger.e(message, stackTrace: stackTrace);
}
