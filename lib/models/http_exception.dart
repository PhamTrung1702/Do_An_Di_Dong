// lib/models/http_exception.dart

class HttpException implements Exception {
  final String message;

  HttpException(this.message);

  @override
  String toString() {
    // Có thể in ra 'HttpException: message'
    return message; 
  }
}