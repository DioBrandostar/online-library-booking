import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/cart_service.dart';
import '../../services/favorites_service.dart';
import '../favorites_screen.dart';
import '../order_history_screen.dart';
import 'validators.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _editing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.updateName(_name.text);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content:
            Text(ok ? 'Profile updated' : (auth.errorMessage ?? 'Error'))));
    if (ok) setState(() => _editing = false);
  }

  String _createdAt(dynamic value) {
    try {
      final d = (value as dynamic).toDate() as DateTime;
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return '—'; // missing data
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final name = auth.displayName.isEmpty ? 'Unknown' : auth.displayName;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Clear the local cart/favorites first; their persisted
              // Firestore copies are kept for this user's next sign-in.
              context.read<CartService>().detachUser();
              context.read<FavoritesService>().detachUser();
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).popUntil((r) => r.isFirst);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              child: Text(name.characters.first.toUpperCase(),
                  style: const TextStyle(fontSize: 32)),
            ),
          ),
          const SizedBox(height: 24),
          Form(
            key: _formKey,
            child: TextFormField(
              controller: _name..text = _editing ? _name.text : name,
              enabled: _editing,
              decoration: const InputDecoration(
                  labelText: 'Name', prefixIcon: Icon(Icons.person)),
              validator: Validators.name,
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(auth.email.isEmpty ? '—' : auth.email),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Member since'),
            subtitle: Text(_createdAt(auth.profile?['createdAt'])),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('My Favorites'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FavoritesScreen(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('My Orders'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OrderHistoryScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          if (_editing)
            ElevatedButton(
              onPressed: auth.isLoading ? null : _save,
              child: const Text('Save'),
            )
          else
            OutlinedButton.icon(
              onPressed: () => setState(() => _editing = true),
              icon: const Icon(Icons.edit),
              label: const Text('Edit name'),
            ),
        ],
      ),
    );
  }
}
