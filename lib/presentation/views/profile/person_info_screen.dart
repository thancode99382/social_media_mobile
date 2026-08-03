import 'package:flutter/material.dart';

class PersonInfoScreen extends StatelessWidget {
  const PersonInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: const Text('Person Info')),
      body: Center(
        child: Text(
          'Person details here',
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(color: color),
        ),
      ),
    );
  }
}
