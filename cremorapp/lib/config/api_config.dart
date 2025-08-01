class ApiConfig {
  // Usamos 'static const' para poder acceder a la variable
  // directamente desde la clase (ApiConfig.baseUrl) sin necesidad
  // de crear una instancia (new ApiConfig()).
  static const String baseUrl = 'http://192.168.100.99:44158';
}