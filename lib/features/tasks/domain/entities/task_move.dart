// Task move entity — board card repositioning.
// (pure Dart — no Flutter imports)
// POST /work/tasks/{id}/move requires { status, index }.

class TaskMoveParams {
  const TaskMoveParams({required this.id, required this.status, required this.index});
  final String id;
  final String status;
  final int index; // 0-based position within the status column
}
