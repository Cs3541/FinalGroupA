import 'dart:async';

import 'package:flutter/material.dart';

import '../models/interview.dart';

class CalendarPresenter extends ChangeNotifier {
  CalendarPresenter({InterviewRepository? repository})
    : _repository = repository ?? InterviewRepository();

  final InterviewRepository _repository;
  StreamSubscription<List<Interview>>? _subscription;
  DateTime selectedDate = DateUtils.dateOnly(DateTime.now());
  DateTime displayedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  List<Interview> interviews = [];
  bool loading = true;
  String? error;
  bool _disposed = false;

  void load() {
    _subscription?.cancel();
    loading = true;
    error = null;
    notifyListeners();
    try {
      _subscription = _repository.watch().listen((items) {
        if (_disposed) return;
        interviews = items;
        loading = false;
        error = null;
        notifyListeners();
      }, onError: (Object failure) => _loadFailed());
    } catch (_) {
      _loadFailed();
    }
  }

  void _loadFailed() {
    if (_disposed) return;
    loading = false;
    error = 'Could not load interviews. Please try again.';
    notifyListeners();
  }

  List<Interview> interviewsOn(DateTime date) => interviews
      .where((item) => DateUtils.isSameDay(item.startsAt, date))
      .toList();

  void selectDay(DateTime date) {
    selectedDate = DateUtils.dateOnly(date);
    displayedMonth = DateTime(date.year, date.month);
    notifyListeners();
  }

  void moveMonth(int offset) {
    final next = DateTime(displayedMonth.year, displayedMonth.month + offset);
    if (next.year < 1900 || next.year > 2200) return;
    displayedMonth = next;
    notifyListeners();
  }

  Future<void> save(Interview interview) => _repository.save(interview);
  Future<void> delete(Interview interview) => _repository.delete(interview.id);

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
