import 'package:material_ui/material_ui.dart';

/// Phase 4: the profile page itself. It is only ever pushed after the fingerprint check
/// succeeds, which the home screen does before navigating here.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Center(
              child: CircleAvatar(
                radius: 46,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: const Icon(Icons.person, size: 52),
              ),
            ),
            const SizedBox(height: 20),
            const _ProfileRow(label: 'Full name', value: 'Amr Elsherif'),
            const _ProfileRow(
              label: 'Email',
              value: 'amr.elsherif@example.com',
            ),
            const SizedBox(height: 20),
            Text(
              'This page opened only after the fingerprint check succeeded.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// One labelled line on the profile page.
class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
