import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../model/product.dart';
import '../../utils/category_labels.dart';
import '../../utils/validators.dart';
import '../../viewmodel/product_viewmodel.dart';

/// Formulário de criar e editar produto (validação com Form + validators).
/// Se [product] for informado, a tela funciona em modo de edição.
class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  String? _category;
  bool _isSaving = false;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _titleController = TextEditingController(text: product?.title ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(2),
    );
    _descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    _category = product?.category;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<ProductViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final price = Validators.parsePrice(_priceController.text)!;
    final category = _category!;

    setState(() => _isSaving = true);

    final String? error;
    if (_isEditing) {
      error = await vm.updateProduct(
        widget.product!.copyWith(
          title: title,
          description: description,
          price: price,
          category: category,
        ),
      );
    } else {
      error = await vm.addProduct(
        title: title,
        price: price,
        category: category,
        description: description,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Produto atualizado' : 'Produto cadastrado'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<ProductViewModel>();
    final categories =
        {
          ...vm.categories,
          ...?(_category == null ? null : <String>[_category!]),
        }.toList()..sort(
          (first, second) =>
              CategoryLabels.label(first)
                  .compareTo(CategoryLabels.label(second)),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar produto' : 'Novo produto'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Preencha os campos abaixo. Os itens marcados são '
                        'obrigatórios; ao salvar, os dados são enviados à API '
                        'e guardados neste aparelho.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              enabled: !_isSaving,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Título',
                border: OutlineInputBorder(),
              ),
              validator: (value) => Validators.title(
                value,
                isDuplicate: (title) =>
                    vm.titleExists(title, ignoreId: widget.product?.id),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              enabled: !_isSaving,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Preço (ex.: 19,90)',
                prefixText: 'US\$ ',
                helperText:
                    'Os preços recebidos da API estão em dólares americanos.',
                border: OutlineInputBorder(),
              ),
              validator: Validators.price,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Categoria',
                border: OutlineInputBorder(),
              ),
              items: categories
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(CategoryLabels.label(c)),
                    ),
                  )
                  .toList(),
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() => _category = value),
              validator: Validators.category,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              enabled: !_isSaving,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                hintText: 'Descreva o produto em pelo menos 10 caracteres',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              validator: Validators.description,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _isEditing ? 'Salvar alterações' : 'Cadastrar produto',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
