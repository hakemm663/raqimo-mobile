import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/tasks/domain/entities/task_group.dart';
import 'package:raqimo/features/workspace/domain/entities/workspace_entities.dart';

WorkTask _t(String id, {String status = 'todo', DateTime? due}) =>
    WorkTask(id: id, title: id, status: status, priority: 'medium', dueDate: due);

void main() {
  // Friday 25 Dec 2026. Business week starts Saturday → week is 19–25 Dec.
  final DateTime now = DateTime(2026, 12, 25, 10, 30);

  group('groupOf', () {
    test('a past due date is Late', () {
      expect(groupOf(_t('a', due: DateTime(2026, 12, 24)), now), TaskGroup.late);
    });

    test('due today is Today, by date not time (midnight-safe)', () {
      expect(groupOf(_t('a', due: DateTime(2026, 12, 25, 23, 59)),
          DateTime(2026, 12, 25, 0, 1)), TaskGroup.today);
    });

    test('later this week is This week', () {
      // weekEnd is Sat 19 + 6 = Fri 25; nothing later falls in-week, so pick a
      // week that still has room: Monday 21 Dec.
      final DateTime mon = DateTime(2026, 12, 21, 9);
      expect(groupOf(_t('a', due: DateTime(2026, 12, 23)), mon), TaskGroup.thisWeek);
    });

    test('beyond this week is Later', () {
      expect(groupOf(_t('a', due: DateTime(2026, 12, 28)), now), TaskGroup.later);
    });

    test('no due date is No date', () {
      expect(groupOf(_t('a'), now), TaskGroup.noDate);
    });

    test('done and cancelled are always Done, even when overdue', () {
      expect(groupOf(_t('a', status: 'done', due: DateTime(2026, 12, 1)), now), TaskGroup.done);
      expect(groupOf(_t('b', status: 'cancelled'), now), TaskGroup.done);
    });
  });

  group('groupTasks', () {
    test('keeps only non-empty buckets, in the fixed order', () {
      final Map<TaskGroup, List<WorkTask>> g = groupTasks(<WorkTask>[
        _t('later', due: DateTime(2026, 12, 31)),
        _t('late', due: DateTime(2026, 12, 20)),
        _t('done', status: 'done'),
        _t('today', due: DateTime(2026, 12, 25)),
      ], now);
      expect(g.keys.toList(), <TaskGroup>[TaskGroup.late, TaskGroup.today, TaskGroup.later, TaskGroup.done]);
    });

    test('sorts inside a bucket by due date, earliest first', () {
      final Map<TaskGroup, List<WorkTask>> g = groupTasks(<WorkTask>[
        _t('d31', due: DateTime(2026, 12, 31)),
        _t('d28', due: DateTime(2026, 12, 28)),
      ], now);
      expect(g[TaskGroup.later]!.map((WorkTask t) => t.id).toList(), <String>['d28', 'd31']);
    });

    test('weekStart is the Saturday on or before the day', () {
      expect(weekStartFor(DateTime(2026, 12, 25)), DateTime(2026, 12, 19));
      expect(weekStartFor(DateTime(2026, 12, 19)), DateTime(2026, 12, 19));
    });
  });
}
