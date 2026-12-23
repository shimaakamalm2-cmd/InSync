import 'package:material_ui/material_ui.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/user.dart';

//create services and hook it with users - projects - everything
class Ticket {
  String? ticketId;
  Project belongingProject;

  Priority priority = Priority.undetermined;

  String title;
  String description;

  DateTime? dueDate;
  DateTime lastUpdated;
  DateTime creationDate;

  UserModel assignedBy;
  List<UserModel> assignedTo;
  bool isConfirmed;
  String status; // todo -> inProgress -> done

  Ticket(this.ticketId, this.belongingProject, this.priority, this.title,
      this.description, this.dueDate, this.lastUpdated, this.creationDate,
      this.assignedBy, this.assignedTo ,this.isConfirmed, {this.status = 'todo'});

    bool get isDone => status == 'done';

    String get priorityText => priority.priorityText;  

}

enum Priority {

  high,
  medium, 
  low,
  undetermined;
  
  //made a getter to return the priority as a string
  String get priorityText {
    switch (this) {
      case Priority.high:
        return 'High';
      case Priority.medium:
        return 'Medium';
      case Priority.low:
        return 'Low';
      case Priority.undetermined:
        return 'Undetermined';
    }
  }
  Color getPriorityColor() {
    switch (this) {
      case high:
        return Colors.red;
      case medium:
        return Colors.yellow;
      case low:
        return Colors.green;
      case undetermined:
        return Colors.grey;
    }
  }
}
