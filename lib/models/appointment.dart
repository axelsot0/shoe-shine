class Appointment {
  final String id;
  final String? clientId;
  final String? clientName;
  final String? serviceId;
  final String serviceName;
  final String? employeeId;
  final String employeeName;
  final String date;
  final String time;
  final String status;
  final String? notes;

  Appointment({
    required this.id,
    this.clientId,
    this.clientName,
    this.serviceId,
    required this.serviceName,
    this.employeeId,
    required this.employeeName,
    required this.date,
    required this.time,
    required this.status,
    this.notes,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] ?? '',
      clientId: json['clientId'],
      clientName: json['clientName'],
      serviceId: json['serviceId'],
      serviceName: json['serviceName'] ?? '',
      employeeId: json['employeeId'],
      employeeName: json['employeeName'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
      status: json['status'] ?? '',
      notes: json['notes'],
    );
  }
}
