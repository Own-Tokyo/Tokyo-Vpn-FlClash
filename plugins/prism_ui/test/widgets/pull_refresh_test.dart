import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/loading.dart';
import 'package:prism_ui/pull_refresh.dart';

import '../helpers/test_app.dart';

class _Page extends StatefulWidget {
  const _Page({this.enabled = true});

  final bool enabled;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  var refreshes = 0;
  var refreshing = false;
  bool reports = true;
  bool throws = false;

  void refresh() {
    refreshes++;
    if (throws) {
      throw StateError('refresh');
    }
    if (reports) {
      Future.microtask(() => set(true));
    }
  }

  void set(bool value) => setState(() => refreshing = value);

  @override
  Widget build(BuildContext context) {
    return PullRefresh(
      onRefresh: refresh,
      refreshing: refreshing,
      enabled: widget.enabled,
      semanticLabel: 'Refresh',
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        children: [
          for (var i = 0; i < 3; i++)
            SizedBox(height: 60, child: Text('row $i')),
        ],
      ),
    );
  }
}

void main() {
  final page = find.byType(_Page);
  _PageState state(WidgetTester tester) => tester.state<_PageState>(page);
  double rowTop(WidgetTester tester) =>
      tester.getTopLeft(find.text('row 0')).dy;

  Future<void> pull(
    WidgetTester tester,
    double distance, {
    int hold = 0,
  }) async {
    final gesture = await tester.startGesture(const Offset(100, 300));
    for (var moved = 0.0; moved < distance; moved += 8) {
      await gesture.moveBy(const Offset(0, 8));
      await tester.pump(const Duration(milliseconds: 16));
    }
    for (var i = 0; i < hold; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
  }

  Future<void> elapse(WidgetTester tester, Duration total) async {
    for (
      var t = Duration.zero;
      t < total;
      t += const Duration(milliseconds: 16)
    ) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> mount(WidgetTester tester) async {
    await tester.pumpWidget(const HostApp(home: _Page()));
    await tester.pump();
  }

  testWidgets('a pull past the threshold refreshes once and settles back', (
    tester,
  ) async {
    await mount(tester);
    final rest = rowTop(tester);

    await pull(tester, 400);
    await elapse(tester, const Duration(milliseconds: 400));
    expect(state(tester).refreshes, 1);
    expect(find.byType(ActivityIndicator), findsOneWidget);
    expect(rowTop(tester) - rest, closeTo(PullRefreshMetrics.dock, 0.5));

    state(tester).set(false);
    await tester.pump();
    await elapse(tester, const Duration(seconds: 1));
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refresh begun without a pull opens the gap as a pull would', (
    tester,
  ) async {
    await mount(tester);
    final rest = rowTop(tester);

    state(tester).set(true);
    await elapse(tester, const Duration(milliseconds: 400));
    expect(find.byType(ActivityIndicator), findsOneWidget);
    expect(rowTop(tester) - rest, closeTo(PullRefreshMetrics.dock, 0.5));
    expect(state(tester).refreshes, 0);

    state(tester).set(false);
    await tester.pump();
    await elapse(tester, const Duration(seconds: 1));
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });

  testWidgets('a disabled page shows no gap for a refresh under way', (
    tester,
  ) async {
    await tester.pumpWidget(const HostApp(home: _Page(enabled: false)));
    await tester.pump();
    final rest = rowTop(tester);

    state(tester).set(true);
    await elapse(tester, const Duration(milliseconds: 400));
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });

  testWidgets('a pull on a disabled page refreshes nothing', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const HostApp(home: _Page(enabled: false)));
    await tester.pump();
    expect(
      tester
          .getSemantics(find.byType(ListView))
          .getSemanticsData()
          .customSemanticsActionIds,
      isEmpty,
    );
    handle.dispose();

    await pull(tester, 400);
    await elapse(tester, const Duration(seconds: 1));

    expect(state(tester).refreshes, 0);
    expect(find.byType(ActivityIndicator), findsNothing);
  });

  testWidgets('a pull let go short of the threshold refreshes nothing', (
    tester,
  ) async {
    await mount(tester);
    final rest = rowTop(tester);

    await pull(tester, 60);
    await elapse(tester, const Duration(seconds: 1));

    expect(state(tester).refreshes, 0);
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });

  testWidgets('a refresh that never reports loading lets the page go', (
    tester,
  ) async {
    await mount(tester);
    state(tester).reports = false;
    final rest = rowTop(tester);

    await pull(tester, 400);
    await elapse(tester, const Duration(seconds: 2));

    expect(state(tester).refreshes, 1);
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });

  testWidgets('a refresh that throws lets the page go', (tester) async {
    await mount(tester);
    state(tester).throws = true;
    final rest = rowTop(tester);

    await pull(tester, 400);
    await elapse(tester, const Duration(seconds: 2));

    expect(tester.takeException(), isStateError);
    expect(state(tester).refreshes, 1);
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });

  testWidgets('reduced motion lands the gap and closes it at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await mount(tester);
    final rest = rowTop(tester);

    await pull(tester, 400);
    await elapse(tester, const Duration(milliseconds: 600));
    expect(rowTop(tester) - rest, closeTo(PullRefreshMetrics.dock, 0.5));
    expect(
      tester
          .widget<ActivityPresence>(find.byType(ActivityPresence))
          .animation
          .value,
      1,
    );

    state(tester).set(false);
    await tester.pump();
    await elapse(tester, const Duration(milliseconds: 50));
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });

  testWidgets('the page offers refresh to a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await mount(tester);
    final node = tester.getSemantics(find.byType(ListView));
    final ids = node.getSemanticsData().customSemanticsActionIds!;
    expect(CustomSemanticsAction.getAction(ids.single)?.label, 'Refresh');

    tester.semantics.performAction(
      find.semantics.byPredicate((other) => other.id == node.id),
      SemanticsAction.customAction,
      args: ids.single,
    );
    await tester.pump();
    expect(state(tester).refreshes, 1);

    tester.semantics.performAction(
      find.semantics.byPredicate((other) => other.id == node.id),
      SemanticsAction.customAction,
      args: ids.single,
    );
    await tester.pump();
    expect(state(tester).refreshes, 1);
    handle.dispose();
  });

  testWidgets('pulls in quick succession end at rest', (tester) async {
    await mount(tester);
    final rest = rowTop(tester);

    for (var i = 0; i < 12; i++) {
      await pull(tester, i.isEven ? 400 : 50);
      await elapse(tester, Duration(milliseconds: 20 * (i % 5)));
      if (i % 3 == 0) {
        state(tester).set(true);
        await elapse(tester, const Duration(milliseconds: 30));
        state(tester).set(false);
      }
      expect(rowTop(tester).isFinite, isTrue);
    }
    state(tester).set(false);
    await elapse(tester, const Duration(seconds: 3));

    expect(tester.takeException(), isNull);
    expect(find.byType(ActivityIndicator), findsNothing);
    expect(rowTop(tester), rest);
  });
}
