import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../localization/strings.dart';
import '../models/food.dart';
import '../models/statistics.dart';
import 'home.dart';
import 'inventory.dart';
import 'food_form.dart';
import 'details.dart';
import 'settings.dart';
import 'statistics_screen.dart';
import '../database/storage.dart';
import '../database/food_store.dart';
import '../database/browser_storage.dart' as browser;
import '../models/samples.dart';
import '../services/reminders.dart';
import '../widgets/common.dart';

class Dashboard extends StatefulWidget {
  final SharedPreferences prefs;
  final VoidCallback appearanceChanged;
  const Dashboard(this.prefs, this.appearanceChanged, {super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WidgetsBindingObserver {
  static const tabs = ['home', 'inventory', 'stats', 'settings'];
  static const icons = [
    Icons.home_outlined,
    Icons.kitchen_outlined,
    Icons.bar_chart,
    Icons.settings_outlined,
  ];
  FoodStore? practice;
  FoodStore get store => practice ?? DatabaseHelper.instance;
  void toggleDemo() {
    if (busy) return;
    final armenian = context.t.language == 'hy';
    setState(() {
      practice = practice == null
          ? browser.DatabaseHelper.practice(
              sampleRows(DateTime.now(), armenian: armenian),
            )
          : null;
      foods = [];
      stats = null;
      hasInventory = false;
      history
        ..clear()
        ..add(0);
    });
    unawaited(refresh());
  }

  final reminders = Reminders();
  final history = <int>[0];
  int get index => history.last;
  List<Food> foods = [];
  Statistics? stats;
  bool loading = true, busy = false, hasInventory = false;
  bool loadFailed = false;
  int revision = 0;
  bool get enabled => !kIsWeb && (widget.prefs.getBool('enabled') ?? false);
  int get days => widget.prefs.getInt('days') ?? 2;
  int get minutes => widget.prefs.getInt('minutes') ?? 480;
  Future<void> pending = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(refresh());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !busy) unawaited(refresh());
  }

  // Serialize scheduling so that the newest inventory always wins.
  Future<void> schedule({bool force = false}) {
    if (practice != null || kIsWeb || (!force && !enabled)) {
      return Future.value();
    }
    final savedFoods = foods;
    pending = pending.then((_) async {
      if (!mounted) return;
      try {
        final t = Strings(widget.prefs.getString('language') ?? 'hy');
        await reminders.sync(savedFoods, t, days, minutes, enabled: enabled);
      } catch (e) {
        if (mounted) message(context, context.t('failed'));
      }
    });
    return pending;
  }

  Future<void> refresh() async {
    final request = ++revision;
    final needStats = index == 2;
    setState(() {
      loading = true;
      loadFailed = false;
    });
    try {
      final items = await store.getFoods();
      if (!mounted || request != revision) return;
      final totals = needStats ? await store.getStatistics() : null;
      if (!mounted || request != revision) return;
      setState(() {
        foods = items;
        hasInventory = true;
        stats = totals;
        loading = false;
      });
      await schedule();
    } catch (e) {
      if (!mounted || request != revision) return;
      setState(() {
        loading = false;
        loadFailed = true;
      });
    }
  }

  void navigate(int next) {
    if (next == index || busy) return;
    setState(() {
      if (history.contains(next)) {
        history.removeRange(history.indexOf(next) + 1, history.length);
      } else {
        history.add(next);
      }
    });
    unawaited(refresh());
  }

  void back() {
    if (history.length > 1) navigate(history[history.length - 2]);
  }

  Future<void> add() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => FoodForm(store: store)),
    );
    if (mounted && saved == true) await refresh();
  }

  void open(Food food) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => Details(food, refresh, store: store)),
    );
  }

  Future<void> change(String key, Object value) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (key == 'enabled' && value == true) {
        if (!await reminders.permission()) {
          if (mounted) message(context, context.t('permission'));
          return;
        }
      }
      final prefs = widget.prefs;
      final saved = await switch (value) {
        bool v => prefs.setBool(key, v),
        int v => prefs.setInt(key, v),
        String v => prefs.setString(key, v),
        _ => Future.value(false),
      };
      if (!mounted) return;
      if (!saved) {
        message(context, context.t('prefsError'));
        return;
      }
      if (key == 'language' || key == 'dark') widget.appearanceChanged();
      if (enabled) {
        if (hasInventory) {
          await schedule();
        } else {
          await refresh();
        }
      } else if (key == 'enabled') {
        await schedule(force: true);
      }
    } catch (e) {
      if (mounted) {
        message(context, context.t(key == 'enabled' ? 'failed' : 'prefsError'));
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> clear() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await store.deleteAllData();
      if (!mounted) return;
      revision++;
      setState(() {
        foods = [];
        hasInventory = true;
        stats = null;
        loadFailed = false;
        loading = false;
      });
      message(context, context.t('cleared'));
      await schedule(force: true);
    } catch (e) {
      if (mounted) message(context, context.t('database'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget content(Strings t) {
    if (index == 3) {
      return Column(
        children: [
          if (loadFailed)
            TextButton(
              onPressed: refresh,
              child: Text('${t('database')}  ${t("retry")}'),
            ),
          Expanded(
            child: Settings(
              dark: widget.prefs.getBool('dark') ?? false,
              demo: practice != null,
              toggleDemo: toggleDemo,
              enabled: enabled,
              days: days,
              minutes: minutes,
              change: change,
              clear: clear,
              busy: busy,
            ),
          ),
        ],
      );
    }
    if (loadFailed) {
      return Center(child: Notice(t('database'), retry: refresh));
    }
    if (loading && (!hasInventory || index == 2)) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      onRefresh: refresh,
      child: switch (index) {
        0 => Home(foods, open, add),
        1 => Inventory(foods, open, add),
        _ => StatisticsScreen(stats!),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) back();
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [
            if (practice != null && MediaQuery.sizeOf(context).width < 500)
              IconButton(
                tooltip: t('exitDemo'),
                onPressed: busy ? null : toggleDemo,
                icon: const Icon(Icons.exit_to_app),
              )
            else if (practice != null)
              TextButton.icon(
                onPressed: busy ? null : toggleDemo,
                icon: const Icon(Icons.exit_to_app),
                label: Text(t('exitDemo')),
              ),
          ],
          leading: index == 0
              ? Icon(Icons.eco, color: Theme.of(context).colorScheme.primary)
              : BackButton(onPressed: back),
          title: Text(
            index == 0 ? 'FoodWise' : t(tabs[index]),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: content(t),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: navigate,
          labelBehavior:
              MediaQuery.sizeOf(context).width < 500 && t.language == 'hy'
              ? NavigationDestinationLabelBehavior.onlyShowSelected
              : NavigationDestinationLabelBehavior.alwaysShow,
          labelTextStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 11)),
          destinations: [
            for (var i = 0; i < tabs.length; i++)
              NavigationDestination(icon: Icon(icons[i]), label: t(tabs[i])),
          ],
        ),
      ),
    );
  }
}
