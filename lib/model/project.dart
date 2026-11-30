import 'package:cloud_firestore/cloud_firestore.dart';
//revise on logic and create services
class Project {
  String projId;
  String name;
  String description;
  String projectSummary;
  DateTime creationDate;
  int progression;

  Project(this.projId, this.name, this.description,this.projectSummary,this.creationDate, this.progression);

  factory Project.fromMap(Map<String, dynamic> map, String id) {
    return Project(
      id, // we shouldnt map it since its already a doc id by firestore
      map['name'] as String? ?? '',
      map['description'] as String? ?? '',
      map['projectSummary'] as String? ?? '',
      (map['creationDate'] as Timestamp?)?.toDate() ?? DateTime.now(),//saved as Firestore Timestamp
      (map['progression'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'projectSummary': projectSummary,
      'creationDate': Timestamp.fromDate(creationDate),
      'progression': progression,
    };
  }
}
