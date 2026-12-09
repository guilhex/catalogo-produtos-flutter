/// Erro de comunicação com a API, com mensagem pronta para o usuário.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
