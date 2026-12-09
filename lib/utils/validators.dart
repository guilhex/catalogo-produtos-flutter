/// Regras de validação do formulário de produto.
/// Cada função devolve a mensagem de erro, ou null quando o valor é válido.
class Validators {
  Validators._();

  static String? title(
    String? value, {
    bool Function(String title)? isDuplicate,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe o título';
    if (text.length < 3) return 'O título deve ter pelo menos 3 caracteres';
    if (isDuplicate != null && isDuplicate(text)) {
      return 'Já existe um produto com esse título';
    }
    return null;
  }

  /// Converte o texto do campo em número (aceita vírgula ou ponto).
  static double? parsePrice(String? value) {
    return double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  }

  static String? price(String? value) {
    if ((value ?? '').trim().isEmpty) return 'Informe o preço';
    final parsed = parsePrice(value);
    if (parsed == null) return 'Preço inválido (ex.: 19,90)';
    if (parsed <= 0) return 'O preço deve ser maior que zero';
    return null;
  }

  static String? category(String? value) {
    if (value == null || value.isEmpty) return 'Selecione a categoria';
    return null;
  }

  static String? description(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Informe a descrição';
    if (text.length < 10) {
      return 'A descrição deve ter pelo menos 10 caracteres';
    }
    return null;
  }
}
