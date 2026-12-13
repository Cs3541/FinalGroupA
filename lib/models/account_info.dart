import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum ThemeOption {
  blue('Blue', Colors.blue),
  red('Red', Colors.red),
  purple('Purple', Colors.purple),
  dark('Dark', Colors.grey);

  final String label;
  final Color seedColor;
  const ThemeOption(this.label, this.seedColor);

  static ThemeOption fromName(String? name) {
    return ThemeOption.values.firstWhere(
      (e) => e.name == name,
      orElse: () => ThemeOption.dark, 
    );
  }
}


class AccountInfo {
  final String name;
  final DateTime birthday;
  final ThemeOption theme;

  const AccountInfo({
    required this.name,
    required this.birthday,
    this.theme = ThemeOption.dark,
  });

  Map<String, dynamic> toMap(){
    return  {
      'name': name,
      'birthday': Timestamp.fromDate(birthday),
      'theme': theme.name,
    };
  }

  factory AccountInfo.fromMap(Map<String, dynamic> map) {
    final birthdayTs = map['birthday'] as Timestamp?;
    return AccountInfo(name: map['name'] as String? ?? '', birthday: birthdayTs?.toDate() ?? DateTime(2000),
    theme:ThemeOption.fromName(map['theme'] as String?));
  }

  AccountInfo copyWith({
    String? name,
    DateTime? birthday,
    ThemeOption? theme,
  }) {
    return AccountInfo(
      name: name ?? this.name,
      birthday: birthday ?? this.birthday,
      theme: theme ?? this.theme,
    );
  }
}

