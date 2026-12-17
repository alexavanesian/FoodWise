import 'package:flutter/material.dart';

import '../models/food.dart';

extension Labels on BuildContext {
  Strings get t => Strings(Localizations.localeOf(this).languageCode);
}

class Strings {
  final String language;
  const Strings(this.language);
  String call(String key) {
    final pair = labels[key]!;
    return language == 'hy' ? pair.$2 : pair.$1;
  }

  String timing(int days) => switch (days) {
    < 0 => call('expired'),
    0 => call('today'),
    1 => call('tomorrow'),
    _ => language == 'hy' ? '$days օրից' : 'In $days days',
  };
  String before(int days) => language == 'hy'
      ? '$days օր առաջ'
      : days == 1
      ? '1 day before'
      : '$days days before';
  String amount(Food food) => '${number(food.quantity)} ${call(food.unit)}';
  String number(num value) =>
      value.toString().replaceFirst(RegExp(r'\.0+$'), '');
  String money(num value) => '${number(value)} ֏';
  String reminder(String name, int days) => language == 'hy'
      ? '$name • Ժամկետը՝ $days օրից'
      : '$name expires in $days ${days == 1 ? 'day' : 'days'}';

  static const labels = <String, (String, String)>{
    'home': ('Home', 'Գլխավոր'),
    'inventory': ('My Food', 'Իմ մթերքը'),
    'stats': ('Statistics', 'Վիճակագրություն'),
    'settings': ('Settings', 'Կարգավորումներ'),
    'total': ('Total food items', 'Ընդհանուր մթերք'),
    'stored': ('Currently in storage', 'Պահպանվող մթերք'),
    'soon': ('Expiring soon', 'Շուտով ժամկետանց'),
    'days': ('≤ 3 days', '≤ 3 օր'),
    'expired': ('Expired', 'Ժամկետանց'),
    'today': ('Today', 'Այսօր'),
    'tomorrow': ('Tomorrow', 'Վաղը'),
    'noneSoon': (
      'Nothing expires in the next three days.',
      'Առաջիկա երեք օրում ժամկետը լրացող մթերք չկա։',
    ),
    'empty': (
      'Your inventory is empty. Add your first food.',
      'Ցանկը դատարկ է։ Ավելացրեք առաջին մթերքը։',
    ),
    'view': ('View', 'Դիտել'),
    'add': ('Add food', 'Ավելացնել մթերք'),
    'search': ('Search food…', 'Փնտրել մթերք…'),
    'all': ('All', 'Բոլորը'),
    'allFood': ('All food', 'Բոլոր մթերքները'),
    'noMatch': ('No matching food', 'Համապատասխան մթերք չկա'),
    'fridge': ('Fridge', 'Սառնարան'),
    'pantry': ('Pantry', 'Պահարան'),
    'freezer': ('Freezer', 'Սառցախցիկ'),
    'edit': ('Edit food', 'Խմբագրել մթերքը'),
    'name': ('Food name', 'Անվանում'),
    'example': ('e.g. Fresh milk', 'օր․ Թարմ կաթ'),
    'quantity': ('Quantity', 'Քանակ'),
    'unit': ('Unit', 'Միավոր'),
    'storage': ('Storage', 'Պահպանման վայր'),
    'piece': ('pcs', 'հատ'),
    'bottle': ('btl', 'շիշ'),
    'kg': ('kg', 'կգ'),
    'g': ('g', 'գ'),
    'l': ('L', 'լ'),
    'ml': ('ml', 'մլ'),
    'expires': ('Expiration date', 'Ժամկետ'),
    'added': ('Added', 'Ավելացվել է'),
    'price': ('Total price (֏, optional)', 'Ընդհանուր գին (֏, ըստ ցանկության)'),
    'cost': ('Price', 'Գին'),
    'save': ('Save food', 'Պահպանել մթերքը'),
    'cancel': ('Cancel', 'Չեղարկել'),
    'required': ('Required', 'Պարտադիր է'),
    'invalid': ('Check the entered values', 'Ստուգեք մուտքագրված արժեքները'),
    'details': ('Food details', 'Մթերքի մանրամասներ'),
    'status': ('Status', 'Կարգավիճակ'),
    'usedAction': ('Mark as used', 'Նշել որպես օգտագործված'),
    'wastedAction': ('Mark as wasted', 'Նշել որպես թափված'),
    'delete': ('Delete', 'Հեռացնել'),
    'remove': ('Delete food', 'Հեռացնել մթերքը'),
    'confirm': ('Delete this food?', 'Հեռացնե՞լ մթերքը'),
    'period': ('Last 30 days', 'Վերջին 30 օր'),
    'used': ('Used', 'Օգտագործված'),
    'wasted': ('Wasted', 'Թափված'),
    'savings': ('Estimated savings', 'Խնայված գումար (մոտավոր)'),
    'noPrices': (
      'No recorded prices for used food',
      'Օգտագործված մթերքի գներ չկան',
    ),
    'priced': (
      'Used items with recorded prices',
      'Օգտագործված մթերք՝ նշված գնով',
    ),
    'mostUsed': ('Most used food', 'Ամենաշատ օգտագործված մթերքը'),
    'selectChart': (
      'Select a bar to see foods',
      'Ընտրեք սյունակը՝ մթերքները տեսնելու համար',
    ),
    'noUsed': ('No food marked as used', 'Օգտագործված մթերք չկա'),
    'top': ('Most wasted food', 'Ամենաշատ թափված մթերքը'),
    'noWaste': ('No waste recorded', 'Թափված մթերք չկա'),
    'noStats': (
      'Mark food as used or wasted to see results.',
      'Արդյունքների համար նշեք օգտագործված կամ թափված մթերքը։',
    ),
    'androidReminders': (
      'Expiration reminders are available in the Android app.',
      'Ժամկետի հիշեցումները հասանելի են Android հավելվածում։',
    ),
    'reminders': ('Expiration reminders', 'Ժամկետի հիշեցումներ'),
    'notify': ('Notify me', 'Ծանուցել'),
    'time': ('Reminder time', 'Հիշեցման ժամ'),
    'dark': ('Dark mode', 'Մուգ ռեժիմ'),
    'demo': ('Classroom demo', 'Ուսումնական ռեժիմ'),
    'demoHint': (
      'Try sample food and statistics. Leaving the demo discards only your practice changes.',
      'Փորձեք օրինակելի տվյալներով։ Ռեժիմից դուրս գալիս կջնջվեն միայն փորձնական փոփոխությունները։',
    ),
    'exitDemo': ('Exit demo', 'Ավարտել փորձարկումը'),
    'sampleClear': ('Clear sample data', 'Ջնջել փորձնական տվյալները'),
    'sampleWarning': (
      'Only the sample inventory and its history will be cleared.',
      'Կջնջվեն միայն փորձնական մթերքներն ու դրանց պատմությունը։',
    ),
    'share': ('Share of completed items', 'Ավարտված գրառումների բաժինը'),
    'language': ('Language', 'Լեզու'),
    'data': ('Data & storage', 'Տվյալներ և հիշողություն'),
    'clear': ('Delete all data', 'Ջնջել բոլոր տվյալները'),
    'warning': (
      'Permanently delete all food and statistics?',
      'Ընդմիշտ ջնջե՞լ բոլոր մթերքները և վիճակագրությունը։',
    ),
    'cleared': (
      'Food and statistics deleted',
      'Մթերքները և վիճակագրությունը ջնջվել են',
    ),
    'about': ('About FoodWise', 'FoodWise-ի մասին'),
    'retry': ('Retry', 'Կրկին փորձել'),
    'database': (
      'Could not load or save food on this device. Try again.',
      'Չհաջողվեց բեռնել կամ պահպանել մթերքը։ Կրկին փորձեք։',
    ),
    'ingredients': (
      'Online ingredients (English)',
      'Մթերքների առցանց ցանկ (անգլերեն)',
    ),
    'lookupFailed': (
      'Could not load the list. You can still type the food name.',
      'Ցանկը չբեռնվեց։ Կարող եք ինքնուրույն գրել մթերքի անունը։',
    ),
    'missing': (
      'Food no longer available. Refresh the list.',
      'Մթերքն այլևս հասանելի չէ։ Թարմացրեք ցանկը։',
    ),
    'permission': (
      'Allow notifications in Android settings.',
      'Թույլատրեք ծանուցումները Android-ի կարգավորումներում։',
    ),
    'failed': (
      'Could not update reminders. Check permissions and retry.',
      'Հիշեցումները չթարմացվեցին։ Ստուգեք թույլտվությունները և կրկին փորձեք։',
    ),
    'prefsError': (
      'Could not save settings',
      'Չհաջողվեց պահպանել կարգավորումները',
    ),
  };
}
