
enum TaskStatus {
  open,
  allotted,
  done,
}

class Task {
  final String taskId;
  final DateTime dateTime;
  final String location;
  final String clientId;
  final String? workerId;
  final String description;
  final String profession;
  final TaskStatus status;
  final Duration duration;

  Task({
    required this.taskId,
    required this.dateTime,
    required this.location,
    required this.clientId,
    this.workerId,
    required this.description,
    required this.profession,
    required this.status,
    required this.duration,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      taskId: json['id'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      location: json['location'] as String,
      clientId: json['clientId'] as String,
      workerId: json['workerId'] as String?,
      description: json['description'] as String,
      profession: json['profession'] as String,
      status: TaskStatus.values.firstWhere(
        (s) => s.name.toUpperCase() == json['status'],
      ),
      duration: Duration(
        microseconds: ((json['durationHours'] as num) * 
            Duration.microsecondsPerHour).round(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dateTime': dateTime.toIso8601String(),
      'durationHours':
          duration.inMicroseconds / Duration.microsecondsPerHour,
      'location': location,
      'description': description,
      'profession': profession,
    };
  }

  Task copyWith({
    String? workerId,
    TaskStatus? status,
  }) {
    return Task(
      taskId: taskId,
      dateTime: dateTime,
      location: location,
      clientId: clientId,
      workerId: workerId ?? this.workerId,
      description: description,
      profession: profession,
      status: status ?? this.status,
      duration: duration,
    );
  }
}
