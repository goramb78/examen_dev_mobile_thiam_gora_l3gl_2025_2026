
import 'dart:convert';
import 'package:flutter/material.dart';

class Project {
  final String id;
  final String userId;      ///  Lien avec l'utilisateur
  final String name;
  final String description;
  final Color color;
  final DateTime createdAt;

  Project({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    this.color = const Color(0xFF0293ED),
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Project copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    Color? color,
    DateTime? createdAt,
  }) {
    return Project(
      id:          id ?? this.id,
      userId:      userId ?? this.userId,
      name:        name ?? this.name,
      description: description ?? this.description,
      color:       color ?? this.color,
      createdAt:   createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id':          id,
      'userId':      userId,
      'name':        name,
      'description': description,
      'color':       color.toARGB32(), ///  remplace color.value (deprecated)
      'createdAt':   createdAt.toIso8601String(),
    };
  }

  factory Project.fromMap(Map<String, dynamic> map) {
    return Project(
      id:          map['id'],
      userId:      map['userId'] ?? '',
      name:        map['name'],
      description: map['description'],
      color:       map['color'] != null
          ? Color(map['color'])
          : const Color(0xFF0293ED),
      createdAt:   DateTime.parse(map['createdAt']),
    );
  }

  String toJson() => json.encode(toMap());

  factory Project.fromJson(String source) =>
      Project.fromMap(json.decode(source));

  @override
  String toString() {
    return 'Project(id: $id, userId: $userId, name: $name)';
  }
}
