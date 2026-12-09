# Catálogo de Produtos: aplicativo Flutter com CRUD via API REST

**Disciplina:** Desenvolvimento para Dispositivos Móveis  
**Curso:** Sistemas de Informação — IF Goiano, Campus Urutaí  
**Professor:** Júnio César de Lima  
**Autor:** Guilherme Pereira da Silva

## Resumo

Este trabalho descreve o desenvolvimento de um aplicativo móvel para consulta e gerenciamento de produtos. A aplicação foi implementada com Flutter e Dart, consome a API REST DummyJSON e organiza o código em camadas inspiradas em MVVM. O estado compartilhado é gerenciado com Provider. A interface oferece abas, listas dinâmicas, filtros por categoria e formulários com validação. Como a API simula operações de escrita sem persistir mudanças no servidor, o aplicativo mantém um cache local durável de cadastros, edições e exclusões, além dos favoritos. Foram executados testes automatizados, análise estática do código Dart e compilação para Web e Android.

**Palavras-chave:** Flutter; API REST; CRUD; MVVM; Provider; validação.

## 1. Introdução

Aplicativos que apresentam dados remotos precisam lidar com carregamento, falhas de conexão e atualização de várias telas. Este projeto aplica conceitos de desenvolvimento móvel vistos na disciplina em um catálogo de produtos: a interface consulta dados de uma API, permite operações de criação, leitura, atualização e exclusão (CRUD) e comunica mudanças de estado entre telas.

A organização separa apresentação, estado e acesso a dados. Essa divisão acompanha as orientações de arquitetura e gerenciamento de estado documentadas pelo Flutter (FLUTTER, s.d.-a; FLUTTER, s.d.-b). O projeto é uma demonstração acadêmica e não pretende funcionar como sistema de estoque ou comércio eletrônico em produção.

## 2. Objetivos

### 2.1 Objetivo geral

Desenvolver um aplicativo Flutter que consuma uma API REST e demonstre um fluxo CRUD para produtos.

### 2.2 Objetivos específicos

- Modelar produtos e converter dados JSON recebidos e enviados pela API.
- Separar interface, estado e acesso a dados em camadas compreensíveis.
- Compartilhar estado entre abas usando Provider.
- Exibir produtos em listas e oferecer navegação por abas.
- Validar os dados do formulário antes do envio.
- Tratar estados de carregamento, erro e lista vazia.

## 3. Metodologia

O trabalho caracteriza-se como pesquisa aplicada, com implementação de um protótipo de software. O desenvolvimento foi organizado nas etapas seguintes:

1. **Levantamento dos requisitos da disciplina:** consumo de API, CRUD, abas, listas, Provider, MVVM e validação.
2. **Escolha da fonte de dados:** seleção do recurso `products` da DummyJSON, uma API pública para exemplos e prototipagem (DUMMYJSON, s.d.).
3. **Modelagem e acesso a dados:** criação da entidade `Product`, do serviço HTTP e do repositório.
4. **Gerenciamento de estado e persistência local:** implementação de `ChangeNotifier` nos ViewModels, conexão por Provider e cache serializado com `shared_preferences`.
5. **Construção da interface:** criação das abas Produtos, Favoritos e Sobre; listas; formulário de cadastro e edição.
6. **Validação e verificação:** implementação de regras de formulário, execução de testes unitários, análise estática e compilação Web.

As decisões de arquitetura e interface foram orientadas pelas aulas da disciplina e pela documentação oficial do Flutter. A avaliação técnica deste protótipo cobre as regras de validação e a compilação; os fluxos CRUD devem também ser exercitados manualmente em um emulador ou dispositivo com conexão à internet antes da apresentação.

## 4. Arquitetura e tecnologias

O projeto adota uma separação em camadas inspirada em MVVM. A View apresenta os dados e encaminha ações; o ViewModel mantém o estado observável e disponibiliza comandos; o Repository concentra o acesso aos dados da aplicação; e o Service realiza as requisições HTTP.

| Camada | Responsabilidade | Implementação |
|---|---|---|
| Model | Representar produto e converter JSON | `lib/model/product.dart` |
| View | Exibir abas, listas, cartões e formulários | `lib/view/` |
| ViewModel | Guardar estado e coordenar comandos | `lib/viewmodel/` |
| Repository | Mediar dados entre ViewModel e serviço | `lib/repository/` |
| Service | Executar requisições à DummyJSON | `lib/service/product_service.dart` |
| Utilitários | Validar campos e representar erros de API | `lib/utils/` |

Provider conecta os ViewModels à árvore de widgets e notifica as telas quando o estado muda (PROVIDER, s.d.). O catálogo contém três abas e usa listas dinâmicas. A tela de formulário é reutilizada para cadastro e edição.

## 5. Funcionalidades e validações

O aplicativo consulta produtos, cria registros, edita os campos disponíveis e remove registros da lista após uma confirmação. O catálogo usa cartões em grade responsiva, busca por nome ou categoria, filtros selecionáveis para cada categoria, ordenação por nome ou preço, favoritos e atualização por gesto de deslizar para baixo. As categorias da API são traduzidas para rótulos em português; os valores originais são mantidos no envio.

| Campo | Regra aplicada |
|---|---|
| Título | Obrigatório, mínimo de três caracteres e sem duplicidade |
| Preço | Obrigatório, numérico, maior que zero; aceita vírgula ou ponto decimal |
| Categoria | Obrigatória, selecionada em uma lista |
| Descrição | Obrigatória, mínimo de dez caracteres |

As regras ficam centralizadas em `lib/utils/validators.dart` e são chamadas pelos campos do formulário.

## 6. API e limitações

A aplicação usa os endpoints de produtos da DummyJSON: `GET /products?limit=0`, `POST /products/add`, `PUT /products/{id}` e `DELETE /products/{id}`. O parâmetro `limit=0` solicita todos os produtos, pois a API limita a resposta padrão a 30 itens (DUMMYJSON, s.d.). No cadastro, o serviço lê o produto retornado pela API e o ViewModel usa o ID gerado pela fonte de dados.

A DummyJSON informa que criação, atualização e exclusão simulam as operações e não alteram os dados persistidos no servidor (DUMMYJSON, s.d.). Para manter o fluxo CRUD entre sessões, o aplicativo salva o último catálogo, as alterações locais e os IDs excluídos com `shared_preferences`. Ao consultar novamente, combina os dados da API com as alterações locais. O cache não sincroniza com outros dispositivos. A API fornece nomes e descrições em inglês; os rótulos da interface e as categorias são apresentados em português, enquanto os textos originais são preservados para as operações de edição.

## 7. Verificação e resultados

Os testes automatizados verificam campos vazios, limites mínimos, títulos duplicados, preços com vírgula ou ponto decimal, tradução e filtragem de categorias, consulta integral (`limit=0`), métodos dos endpoints CRUD, ID do cadastro, persistência após recriar o repositório, modo offline e as telas principais. As capturas em `docs/screenshots/` usam dados de demonstração e fontes reais; não dependem de chamadas de rede. Na verificação realizada para esta versão, os testes passaram, a análise estática Dart terminou sem apontamentos e as compilações Web e Android debug foram concluídas.

O código implementa as funcionalidades descritas e apresenta estados de carregamento, erro e lista vazia. O cache local mantém o CRUD disponível entre sessões, mas não substitui uma API com persistência remota quando o requisito envolver sincronização entre dispositivos ou usuários.

## 8. Conclusão

O protótipo reúne consumo de API REST, operações CRUD, navegação por abas, filtros dinâmicos, estado com Provider, persistência local, separação em camadas inspirada em MVVM e validação de formulários. A estrutura facilita identificar onde ficam a interface, o estado, o armazenamento local e as requisições. Para sincronizar alterações entre usuários ou dispositivos, recomenda-se substituir a DummyJSON por uma API com armazenamento permanente.

## Referências

DUMMYJSON. **Products: API documentation**. Disponível em: <https://dummyjson.com/docs/products>. Acesso em: 9 dez. 2026.

FLUTTER. **Architecture guide**. Disponível em: <https://docs.flutter.dev/app-architecture>. Acesso em: 9 dez. 2026.

FLUTTER. **State management**. Disponível em: <https://docs.flutter.dev/get-started/fundamentals/state-management>. Acesso em: 9 dez. 2026.

FLUTTER. **Work with tabs**. Disponível em: <https://docs.flutter.dev/cookbook>. Acesso em: 9 dez. 2026.

PROVIDER. **provider package**. Disponível em: <https://pub.dev/packages/provider>. Acesso em: 9 dez. 2026.
