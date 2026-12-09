<div align="center">

# 🛍️ Catálogo de Produtos

Aplicativo Flutter para consultar e gerenciar produtos com integração à API DummyJSON, operações CRUD e armazenamento local.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Provider](https://img.shields.io/badge/Estado-Provider-7B1FA2)
![API](https://img.shields.io/badge/API-DummyJSON-2E7D32)

</div>

## ✨ Recursos

- Consulta de produtos da API, com busca, filtros por categoria e ordenação por nome ou preço.
- Cadastro, edição e exclusão com validação e confirmação antes de remover.
- Abas de catálogo e favoritos, com estado compartilhado usando Provider.
- Interface e mensagens em português.
- Cache local de produtos e favoritos, mantido entre sessões.

## 🔌 API e armazenamento

O app consulta `GET /products?limit=0` e demonstra as operações `POST /products/add`, `PUT /products/{id}` e `DELETE /products/{id}`.

A DummyJSON simula as operações de escrita, mas não persiste as alterações no servidor. Para manter o CRUD entre sessões, o app salva localmente cadastros, edições, exclusões e favoritos. Esses dados ficam no aparelho e não são sincronizados com outros usuários ou dispositivos. Os nomes e descrições originais da API são mantidos; os rótulos e categorias da interface são apresentados em português.

## 🧱 Organização

O projeto separa interface, estado e acesso a dados em camadas inspiradas em MVVM:

```text
lib/
├── model/          # Modelo e conversão JSON
├── service/        # Requisições HTTP
├── repository/     # API e persistência local
├── viewmodel/      # Estado e operações do catálogo
├── view/           # Abas, listas e formulários
└── utils/          # Validações e categorias
```

**Tecnologias:** Flutter, Dart, Provider, HTTP e Shared Preferences.

## 🚀 Como executar

Requisitos: Flutter stable e um emulador, dispositivo físico ou navegador.

```bash
flutter pub get
flutter run
```

Para executar no navegador:

```bash
flutter run -d chrome
```

## 🧪 Testes

```bash
flutter test
```

Os testes cobrem validações, operações do catálogo, filtros, confirmação de exclusão e persistência local.

## 📱 Capturas de tela

<table>
  <tr>
    <th>Catálogo</th>
    <th>Filtro por categoria</th>
    <th>Cadastro</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/catalogo.png" width="220" alt="Catálogo de produtos" /></td>
    <td><img src="docs/screenshots/filtro_categoria.png" width="220" alt="Catálogo filtrado por categoria" /></td>
    <td><img src="docs/screenshots/cadastro_produto.png" width="220" alt="Formulário de cadastro" /></td>
  </tr>
  <tr>
    <th>Favoritos</th>
    <th>Confirmação de exclusão</th>
    <th></th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/favoritos.png" width="220" alt="Aba de favoritos" /></td>
    <td><img src="docs/screenshots/confirmar_exclusao.png" width="220" alt="Confirmação antes de excluir" /></td>
    <td></td>
  </tr>
</table>

## 📚 Documentação acadêmica

Descrição acadêmica: [metodologia, desenvolvimento e resultados](docs/DESCRICAO_ACADEMICA.md).

## 👤 Autor

Guilherme Pereira da Silva
