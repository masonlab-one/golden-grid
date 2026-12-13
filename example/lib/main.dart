import 'package:material_ui/material_ui.dart';

void main() => runApp(
  MaterialApp(
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    darkTheme: ThemeData(colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
    home: const Scaffold(
      body: Center(
        child: PlanCard(name: 'Pro', price: 'PKR 2,500 / month'),
      ),
    ),
  ),
);

/// A small card whose layout must hold in both directions and both brightnesses.
class PlanCard extends StatelessWidget {
  const PlanCard({required this.name, required this.price, super.key});

  final String name;
  final String price;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.all(16),
      child: ListTile(
        leading: Icon(Icons.workspace_premium, color: colors.primary),
        title: Text(name),
        subtitle: Text(price),
        trailing: FilledButton(onPressed: () {}, child: const Text('Choose')),
      ),
    );
  }
}
