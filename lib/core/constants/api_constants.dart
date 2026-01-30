class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://dummyjson.com';
  
  // Auth endpoints
  static const String loginEndpoint = '/auth/login';
  
  // Todos endpoints
  static const String todosEndpoint = '/todos';
  
  // Headers
  static const String contentTypeHeader = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String authorizationHeader = 'Authorization';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
