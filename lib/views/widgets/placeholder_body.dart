import 'package:flutter/material.dart';

/// Isi sementara. Ganti saat halaman sudah dibuat.
class PlaceholderBody extends StatelessWidget {
  const PlaceholderBody({
    super.key,
    required this.owner,
    required this.todo,
    this.actions = const [],
  });

  final String owner;
  final String todo;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(owner, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(todo, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ...actions,
          ],
        ),
      ),
    );
  }
}
