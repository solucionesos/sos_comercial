import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final int id;
  final String name;
  final String contact;
  final double debt;
  final bool overdue;

  const Customer({
    required this.id,
    required this.name,
    required this.contact,
    required this.debt,
    required this.overdue,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int,
      name: json['name'] as String,
      contact: json['contact'] as String,
      debt: (json['debt'] as num).toDouble(),
      overdue: json['overdue'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'debt': debt,
      'overdue': overdue,
    };
  }

  @override
  List<Object?> get props => [id, name, contact, debt, overdue];
}
