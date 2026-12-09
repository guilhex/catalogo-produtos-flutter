import 'package:catalogo_produtos/utils/category_labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'traduz categorias comuns e mantém chave da API desconhecida legível',
    () {
      expect(CategoryLabels.label('beauty'), 'Beleza');
      expect(CategoryLabels.label('home-decoration'), 'Decoração para casa');
      expect(CategoryLabels.label('new-category'), 'Outras categorias');
    },
  );
}
