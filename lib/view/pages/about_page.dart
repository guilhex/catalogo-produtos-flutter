import 'package:flutter/material.dart';

/// Aba "Sobre": informações do app.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.storefront,
              size: 80,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text('Catálogo de Produtos', style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text(
              'Um catálogo didático para explorar produtos, favoritar itens e '
              'praticar cadastro, consulta, edição e exclusão (CRUD).',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Os rótulos e categorias do aplicativo estão em '
                      'português. A DummyJSON fornece nomes e descrições de '
                      'produtos em inglês; esses textos são mantidos como '
                      'vieram da API para preservar os dados originais. '
                      'As operações de escrita são simuladas pela API. As '
                      'alterações ficam salvas neste aparelho e reaparecem '
                      'quando o catálogo é aberto novamente; elas não são '
                      'sincronizadas entre aparelhos.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Os preços da API são exibidos em dólares americanos.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Dados de demonstração fornecidos por dummyjson.com',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
