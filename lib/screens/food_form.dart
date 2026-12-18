import 'package:flutter/material.dart';

import '../models/food.dart';
import '../database/database_helper.dart';
import '../database/food_store.dart';
import '../widgets/ingredient_picker.dart';
import '../localization/strings.dart';
import '../widgets/common.dart';

class FoodForm extends StatefulWidget {
  final Food? food;
  final FoodStore? store;
  const FoodForm({this.food, this.store, super.key});
  @override
  State<FoodForm> createState() => _FoodFormState();
}

class _FoodFormState extends State<FoodForm> {
  final form = GlobalKey<FormState>();
  final name = TextEditingController(),
      quantity = TextEditingController(),
      price = TextEditingController(),
      date = TextEditingController();
  String unit = 'piece', category = 'fridge';
  DateTime? expires;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    final food = widget.food;
    if (food != null) {
      name.text = food.name;
      quantity.text = food.quantity.toString();
      price.text = food.price?.toString() ?? '';
      expires = food.expires;
      date.text = isoDate(food.expires);
      unit = food.unit;
      category = food.category;
    }
  }

  @override
  void dispose() {
    for (final c in [name, quantity, price, date]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pick() async {
    final result = await showDatePicker(
      context: context,
      initialDate: expires ?? DateTime.now(),
      firstDate: DateTime(1000),
      lastDate: DateTime(9999, 12, 31),
    );
    if (!mounted || result == null) return;
    expires = result;
    date.text = isoDate(result);
  }

  String decimal(String input) => input.trim().replaceAll(',', '.');
  String? validate(String? input, {bool optional = false}) {
    final value = decimal(input ?? '');
    if (value.isEmpty) return optional ? null : context.t('required');
    final pattern = optional
        ? RegExp(r'^\d{1,10}(\.\d{1,2})?$')
        : RegExp(r'^\d{1,7}(\.\d{1,3})?$');
    if (!pattern.hasMatch(value) || (!optional && num.parse(value) <= 0)) {
      return context.t('invalid');
    }
    return null;
  }

  Future<void> save() async {
    if (!form.currentState!.validate()) return;
    final old = widget.food;
    final food = Food(
      id: old?.id,
      name: name.text.trim(),
      quantity: num.parse(decimal(quantity.text)),
      unit: unit,
      category: category,
      expires: expires!,
      added: old?.added ?? DateTime.now(),
      price: price.text.trim().isEmpty ? null : num.parse(decimal(price.text)),
    );
    setState(() => busy = true);
    try {
      if (old == null) {
        await (widget.store ?? DatabaseHelper.instance).insertFood(food);
        if (mounted) Navigator.pop(context, true);
      } else {
        final count = await (widget.store ?? DatabaseHelper.instance)
            .updateFood(food);
        if (!mounted) return;
        if (count == 0) {
          setState(() => busy = false);
          message(context, context.t('missing'));
          return;
        }
        Navigator.pop(context, food);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => busy = false);
      message(context, context.t('database'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    const keyboard = TextInputType.numberWithOptions(decimal: true);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(t(widget.food == null ? 'add' : 'edit'))),
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: busy,
            child: Form(
              key: form,
              child: SingleChildScrollView(
                padding: padding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: name,
                      maxLength: 100,
                      decoration: InputDecoration(
                        labelText: '${t("name")} *',
                        hintText: t('example'),
                        suffixIcon: IconButton(
                          tooltip: t('ingredients'),
                          icon: const Icon(Icons.travel_explore),
                          onPressed: () async {
                            final choice = await showDialog<String>(
                              context: context,
                              builder: (_) => const IngredientPicker(),
                            );
                            if (mounted && choice != null) name.text = choice;
                          },
                        ),
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? t('required')
                          : v!.trim().runes.length > 100
                          ? t('invalid')
                          : null,
                    ),
                    gap,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: quantity,
                            keyboardType: keyboard,
                            decoration: InputDecoration(
                              labelText: '${t("quantity")} *',
                            ),
                            validator: (v) => validate(v),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: unit,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: t('unit')),
                            items: [
                              for (final u in units)
                                DropdownMenuItem(value: u, child: Text(t(u))),
                            ],
                            onChanged: (v) => unit = v ?? unit,
                          ),
                        ),
                      ],
                    ),
                    gap,
                    TextFormField(
                      controller: date,
                      readOnly: true,
                      onTap: pick,
                      decoration: InputDecoration(
                        labelText: '${t("expires")} *',
                        suffixIcon: const Icon(Icons.calendar_month),
                      ),
                      validator: (_) => expires == null ? t('required') : null,
                    ),
                    gap,
                    Heading(t('storage')),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final c in categories)
                          ChoiceChip(
                            label: Text(t(c)),
                            selected: category == c,
                            onSelected: (_) => setState(() => category = c),
                          ),
                      ],
                    ),
                    gap,
                    TextFormField(
                      controller: price,
                      keyboardType: keyboard,
                      decoration: InputDecoration(labelText: t('price')),
                      validator: (v) => validate(v, optional: true),
                    ),
                    gap,
                    if (busy) const LinearProgressIndicator(),
                    gap,
                    FilledButton(
                      onPressed: busy ? null : save,
                      child: Text(t('save')),
                    ),
                    gap,
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(t('cancel')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
