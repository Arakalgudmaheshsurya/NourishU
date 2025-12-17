abstract class IntakeEvent {}

class LoadLastWeek extends IntakeEvent {
  final String userId;
  LoadLastWeek(this.userId);
}

class LoadToday extends IntakeEvent {
  final String userId;
  LoadToday(this.userId);
}

class LoadRange extends IntakeEvent {
  final String userId;
  final DateTime fromUtc;
  final DateTime toUtc;
  LoadRange({required this.userId, required this.fromUtc, required this.toUtc});
}
