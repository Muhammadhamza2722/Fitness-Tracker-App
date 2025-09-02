import 'package:cloud_firestore/cloud_firestore.dart';

class FitnessModel {
  final String id;
  final String type;
  final int calories;
  final int steps;
  final DateTime date;

  FitnessModel({
    required this.id,
    required this.type,
    required this.calories,
    required this.steps,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'calories': calories,
      'steps': steps,
      'date': date,
    };
  }

  factory FitnessModel.fromMap(Map<String, dynamic> map, String docId) {
    return FitnessModel(
      id: docId,
      type: map['type'],
      calories: map['calories'],
      steps: map['steps'],
      date: (map['date'] as Timestamp).toDate(),
    );
  }
}
