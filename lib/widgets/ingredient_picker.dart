import 'package:flutter/material.dart';

import '../localization/strings.dart';
import '../models/ingredient.dart';
import '../services/ingredient_service.dart';

class IngredientPicker extends StatefulWidget {
  const IngredientPicker({super.key});
  @override
  State<IngredientPicker> createState() => _IngredientPickerState();
}

class _IngredientPickerState extends State<IngredientPicker> {
  final service = IngredientService();
  List<Ingredient> ingredients = [];
  String search = '';
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    loadIngredients();
  }

  Future<void> loadIngredients() async {
    setState(() {
      loading = true;
      failed = false;
    });
    try {
      final result = await service.getIngredients();
      if (!mounted) return;
      setState(() {
        ingredients = result;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final matches = ingredients
        .where((item) => item.name.toLowerCase().contains(search))
        .toList();
    return AlertDialog(
      title: Text(t('ingredients')),
      content: SizedBox(
        width: 340,
        height: 320,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : failed
            ? Center(child: Text(t('lookupFailed')))
            : Column(
                children: [
                  TextField(
                    decoration: InputDecoration(hintText: t('search')),
                    onChanged: (value) =>
                        setState(() => search = value.trim().toLowerCase()),
                  ),
                  Expanded(
                    child: matches.isEmpty
                        ? Center(child: Text(t('noMatch')))
                        : ListView.builder(
                            itemCount: matches.length,
                            itemBuilder: (context, index) {
                              final name = matches[index].name;
                              return ListTile(
                                title: Text(name),
                                onTap: () => Navigator.pop(context, name),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t('cancel')),
        ),
        if (failed)
          FilledButton(onPressed: loadIngredients, child: Text(t('retry'))),
      ],
    );
  }
}
