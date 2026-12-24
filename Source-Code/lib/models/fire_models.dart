import 'package:flutter/material.dart';

class FireClassInfo {
  const FireClassInfo({
    required this.code,
    required this.shortLabel,
    required this.title,
    required this.description,
    required this.examples,
    required this.recommended,
    required this.warning,
    required this.color,
  });

  final String code;
  final String shortLabel;
  final String title;
  final String description;
  final String examples;
  final String recommended;
  final String warning;
  final Color color;
}

class ExtinguisherAgent {
  const ExtinguisherAgent({
    required this.name,
    required this.classes,
    required this.accentColor,
  });

  final String name;
  final String classes;
  final Color accentColor;
}

class PassStepInfo {
  const PassStepInfo({
    required this.order,
    required this.letter,
    required this.title,
    required this.description,
    required this.tip,
    required this.warning,
  });

  final int order;
  final String letter;
  final String title;
  final String description;
  final String tip;
  final String warning;
}

class SafetyReminder {
  const SafetyReminder({
    required this.id,
    required this.level,
    required this.title,
    required this.note,
    required this.color,
    this.done = false,
  });

  final String id;
  final String level;
  final String title;
  final String note;
  final Color color;
  final bool done;

  SafetyReminder copyWith({bool? done}) => SafetyReminder(
        id: id,
        level: level,
        title: title,
        note: note,
        color: color,
        done: done ?? this.done,
      );
}
