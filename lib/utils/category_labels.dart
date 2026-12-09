/// Rótulos em português para as categorias enviadas pela DummyJSON.
/// Os valores originais continuam sendo usados nas requisições à API.
class CategoryLabels {
  CategoryLabels._();

  static const Map<String, String> _labels = {
    'beauty': 'Beleza',
    'fragrances': 'Fragrâncias',
    'furniture': 'Móveis',
    'groceries': 'Mercearia',
    'home-decoration': 'Decoração para casa',
    'kitchen-accessories': 'Acessórios de cozinha',
    'laptops': 'Notebooks',
    'mens-shirts': 'Camisetas masculinas',
    'mens-shoes': 'Calçados masculinos',
    'mens-watches': 'Relógios masculinos',
    'mobile-accessories': 'Acessórios para celular',
    'motorcycle': 'Motocicletas',
    'skin-care': 'Cuidados com a pele',
    'smartphones': 'Celulares',
    'sports-accessories': 'Acessórios esportivos',
    'sunglasses': 'Óculos de sol',
    'tablets': 'Tablets',
    'tops': 'Blusas',
    'vehicle': 'Veículos',
    'womens-bags': 'Bolsas femininas',
    'womens-dresses': 'Vestidos',
    'womens-jewellery': 'Joias femininas',
    'womens-shoes': 'Calçados femininos',
    'womens-watches': 'Relógios femininos',
  };

  static String label(String category) =>
      _labels[category] ?? 'Outras categorias';
}
