class HarvestEvent {
  final String id;
  final String treeId;
  final String organizer;
  final DateTime startsAt;
  final DateTime endsAt;
  final int maxParticipants;
  final String? notes;

  const HarvestEvent({
    required this.id,
    required this.treeId,
    required this.organizer,
    required this.startsAt,
    required this.endsAt,
    required this.maxParticipants,
    this.notes,
  });

  factory HarvestEvent.fromJson(Map<String, dynamic> json) => HarvestEvent(
        id: json['id'] as String,
        treeId: json['tree_id'] as String,
        organizer: json['organizer'] as String,
        startsAt: DateTime.parse(json['starts_at'] as String),
        endsAt: DateTime.parse(json['ends_at'] as String),
        maxParticipants: json['max_participants'] as int,
        notes: json['notes'] as String?,
      );
}

enum ReportType { ripe, picked, damaged }

extension ReportTypeX on ReportType {
  String get label {
    switch (this) {
      case ReportType.ripe:
        return 'Fruits mûrs';
      case ReportType.picked:
        return 'Fruits cueillis';
      case ReportType.damaged:
        return 'Fruits abîmés';
    }
  }

  String get emoji {
    switch (this) {
      case ReportType.ripe:
        return '🍎';
      case ReportType.picked:
        return '🧺';
      case ReportType.damaged:
        return '⚠️';
    }
  }

  static ReportType fromString(String value) => ReportType.values
      .firstWhere((r) => r.name == value, orElse: () => ReportType.ripe);
}

class TreeReport {
  final String id;
  final String treeId;
  final ReportType reportType;
  final String? note;
  final DateTime createdAt;

  const TreeReport({
    required this.id,
    required this.treeId,
    required this.reportType,
    this.note,
    required this.createdAt,
  });

  factory TreeReport.fromJson(Map<String, dynamic> json) => TreeReport(
        id: json['id'] as String,
        treeId: json['tree_id'] as String,
        reportType: ReportTypeX.fromString(json['report_type'] as String),
        note: json['note'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}
