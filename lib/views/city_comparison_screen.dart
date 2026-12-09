import 'package:flutter/material.dart';

import '../presenters/city_comparison_presenter.dart';

class CityComparisonScreen extends StatefulWidget {
  const CityComparisonScreen({super.key});

  @override
  State<CityComparisonScreen> createState() => _CityComparisonScreenState();
}

class _CityComparisonScreenState extends State<CityComparisonScreen> {
  final CityComparisonPresenter _presenter =
      CityComparisonPresenter();

  final TextEditingController _searchController =
      TextEditingController();

  bool _loading = true;
  String? _error;

  String? _selectedState;

  String _salarySort = 'High to Low';

  Map<String, double> _cityAverages = {};
  MapEntry<String, double>? _highestCity;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      await _presenter.loadData();

      if (!mounted) return;

      setState(() {
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  void _compareCities() {
    final query = _searchController.text.trim();

    if (query.isEmpty) return;

    final averages =
        _presenter.averageSalaryByCity(query);

    final highest =
        _presenter.highestPayingCity(query);

    setState(() {
      _cityAverages = averages;
      _highestCity = highest;
      _selectedState = null;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _getState(String location) {
  final parts = location.split(',');

  if (parts.length < 2) {
    return '';
  }

  return parts.last.trim();
}

List<MapEntry<String, double>> _filteredResults() {
  var results = _cityAverages.entries.toList();

  // Filter by state
  if (_selectedState != null) {
    results = results.where((entry) {
      return _getState(entry.key) == _selectedState;
    }).toList();
  }

  // Sort by salary
  if (_salarySort == 'High to Low') {
    results.sort(
      (a, b) => b.value.compareTo(a.value),
    );
  } else {
    results.sort(
      (a, b) => a.value.compareTo(b.value),
    );
  }

  return results;
}

List<String> _availableStates() {
  final states = _cityAverages.keys
      .map(_getState)
      .where((state) => state.isNotEmpty)
      .toSet()
      .toList();

  states.sort();

  return states;
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('City Comparison'),
      ),

      body: _loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Error loading data:\n$_error',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'Job Title',
                          hintText: 'Example: Software Engineer',
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: _compareCities,
                        child: const Text('Compare Cities'),
                      ),

                      const SizedBox(height: 24),

                      if (_highestCity != null) ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.emoji_events,
                                  size: 40,
                                ),

                                const SizedBox(height: 8),

                                const Text(
                                  'Highest Paying City',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 8),

                                Text(
                                  _highestCity!.key,
                                  style: const TextStyle(
                                    fontSize: 20,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  '\$${_highestCity!.value.toStringAsFixed(0)} average salary',
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],

                      if (_cityAverages.isNotEmpty) ...[
                        const Text(
                          'Filter Results',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String?>(
                          value: _selectedState,
                          decoration: const InputDecoration(
                            labelText: 'State',
                            border: OutlineInputBorder(),
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('All States'),
                            ),

                            ..._availableStates().map(
                              (state) => DropdownMenuItem<String?>(
                                value: state,
                                child: Text(state),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedState = value;
                            });
                          },
                        ),

                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: _salarySort,
                          decoration: const InputDecoration(
                            labelText: 'Sort Salary',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'High to Low',
                              child: Text('Highest to Lowest'),
                            ),
                            DropdownMenuItem(
                              value: 'Low to High',
                              child: Text('Lowest to Highest'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;

                            setState(() {
                              _salarySort = value;
                            });
                          },
                        ),

                        const SizedBox(height: 24),
                      ],

                      if (_cityAverages.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 40),
                          child: Center(
                            child: Text(
                              'Search for a job title to compare cities.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else ...[
                        const Text(
                          'Average Salary by City',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        ..._filteredResults().map(
                          (entry) => Card(
                            child: ListTile(
                              leading: const Icon(
                                Icons.location_city,
                              ),
                              title: Text(entry.key),
                              trailing: Text(
                                '\$${entry.value.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),
                      ],
                    ],
                  ),
                ),
    );
  }
}