import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AccountInfo {
  final String name;
  final DateTime birthday;   // wake time

  const AccountInfo({
    required this.name,
    required this.birthday,
  });

  Map<String, dynamic> toMap(){
    return  {
      'name': name,
      'birthday': Timestamp.fromDate(birthday),
    };
  }

  factory AccountInfo.fromMap(Map<String, dynamic> map) {
    final birthdayTs = map['birthday'] as Timestamp?;
    return AccountInfo(name: map['name'] as String? ?? '', birthday: birthdayTs?.toDate() ?? DateTime(2000));
  }
}

