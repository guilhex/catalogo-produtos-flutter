import 'package:flutter_test/flutter_test.dart';
import 'package:catalogo_produtos/utils/validators.dart';

void main() {
  group('Validators.title', () {
    test('rejeita valor vazio ou curto', () {
      expect(Validators.title(' '), isNotNull);
      expect(Validators.title('ab'), isNotNull);
    });

    test('aceita título válido e informa duplicidade', () {
      expect(Validators.title('Produto válido'), isNull);
      expect(
        Validators.title('Produto válido', isDuplicate: (_) => true),
        contains('Já existe'),
      );
    });
  });

  group('Validators.price', () {
    test('aceita decimal com vírgula e ponto', () {
      expect(Validators.parsePrice('19,90'), 19.9);
      expect(Validators.parsePrice('19.90'), 19.9);
      expect(Validators.price('19,90'), isNull);
    });

    test('rejeita vazio, não numérico e valor não positivo', () {
      expect(Validators.price(''), isNotNull);
      expect(Validators.price('abc'), isNotNull);
      expect(Validators.price('0'), isNotNull);
      expect(Validators.price('-1'), isNotNull);
    });
  });

  test('exige categoria e descrição com pelo menos dez caracteres', () {
    expect(Validators.category(null), isNotNull);
    expect(Validators.category('beleza'), isNull);
    expect(Validators.description('curta'), isNotNull);
    expect(Validators.description('Descrição válida'), isNull);
  });
}
