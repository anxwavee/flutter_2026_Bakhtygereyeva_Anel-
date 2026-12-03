import 'package:flutter/material.dart';

class CityFilter extends StatelessWidget {
  const CityFilter({
    super.key,
    required this.cities,
    required this.current,
    required this.onChanged,
  });

  final List<String> cities;
  final String? current;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: DropdownButtonFormField<String?>(
        key: ValueKey(Object.hash(current, cities.length)),
        initialValue: current,
        decoration: const InputDecoration(
          labelText: 'Show users from',
          prefixIcon: Icon(Icons.location_city),
        ),
        items: [
          const DropdownMenuItem(value: null, child: Text('All cities')),
          for (final c in cities) DropdownMenuItem(value: c, child: Text(c)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
