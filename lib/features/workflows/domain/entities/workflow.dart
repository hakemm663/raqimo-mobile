import '../../../../core/utils/bi_text.dart';

/// How far a workflow may go without the owner.
enum FlowMode { auto, ask, off }

enum FlowStepKind { check, ai, action, approval, message, wait }

typedef FlowStep = ({String key, FlowStepKind kind, BiText label});

/// What the owner decides about one workflow.
typedef FlowSettings = ({FlowMode mode, double? autoUpTo, int? holdMinutes, bool? sellFromStock});

/// Something Raqimo does alone or prepares for the owner.
class Workflow {
  const Workflow({
    required this.key,
    required this.label,
    required this.builtIn,
    this.mode,
    this.autoUpTo,
    this.holdMinutes,
    this.sellFromStock = false,
    this.steps = const <FlowStep>[],
    this.started = 0,
    this.waiting = 0,
    this.failed = 0,
  });

  final String key;
  final BiText label;

  /// Set on its own page, so it has no switch here.
  final bool builtIn;
  final FlowMode? mode;

  /// Runs alone up to this total. Null or 0: it always asks.
  final double? autoUpTo;

  /// How long an item is kept for a customer. Null: the usual time.
  final int? holdMinutes;

  /// A sale starts with an order from stock instead of a quotation.
  final bool sellFromStock;
  final List<FlowStep> steps;

  /// Runs of the last 30 days.
  final int started;
  final int waiting;
  final int failed;

  bool get isSale => key == 'sale';

  /// It spends or promises money, so running alone needs a limit.
  bool get limited => isSale || key == 'get';

  /// Two workflows only tell the owner something: there is nothing to ask.
  /// Stopping a paid service is always a person's decision, and a pharmacy
  /// never sells or promotes by itself.
  List<FlowMode> modesFor(String? businessType) => <FlowMode>[
        if (key != 'brief' && key != 'grow') FlowMode.ask,
        if (key != 'cost' &&
            !(businessType == 'pharmacy' && const <String>{'sale', 'ads', 'season', 'back'}.contains(key)))
          FlowMode.auto,
        FlowMode.off,
      ];
}

/// [stopped]: the owner stopped everything; nothing new starts.
typedef MyWorkflows = ({bool stopped, List<Workflow> workflows});
