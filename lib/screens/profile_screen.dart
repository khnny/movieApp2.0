import 'package:flutter/material.dart';
import 'package:popcornhub/theme/app_theme.dart';
import 'package:popcornhub/models/profile_model.dart';
import 'package:popcornhub/services/profile_storage.dart';

class ManageProfilesScreen extends StatelessWidget {
  final List<ProfileModel> profiles;
  final VoidCallback onChanged;

  const ManageProfilesScreen({
    super.key,
    required this.profiles,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Profiles'),
      ),
      body: ListView.builder(
        itemCount: profiles.length + 1,
        itemBuilder: (context, index) {
          if (index == profiles.length) {
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.add)),
              title: const Text('Add Profile'),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddProfileScreen(onSaved: () {
                      Navigator.pop(context);
                      onChanged();
                    }),
                  ),
                );
              },
            );
          }
          final profile = profiles[index];
          return ListTile(
            leading: CircleAvatar(
              child: Icon(
                profile.isKid ? Icons.child_care : Icons.person,
              ),
            ),
            title: Text(profile.name),
            subtitle: profile.isKid ? const Text('Kids profile') : null,
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Delete Profile'),
                    content: Text(
                      'Delete "${profile.name}"? This cannot be undone.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ProfileStorage().deleteProfile(profile.id);
                  onChanged();
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddProfileScreen(
                    profile: profile,
                    onSaved: () {
                      Navigator.pop(context);
                      onChanged();
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AddProfileScreen extends StatefulWidget {
  final ProfileModel? profile;
  final VoidCallback onSaved;

  const AddProfileScreen({
    super.key,
    this.profile,
    required this.onSaved,
  });

  @override
  State<AddProfileScreen> createState() => _AddProfileScreenState();
}

class _AddProfileScreenState extends State<AddProfileScreen> {
  final _nameController = TextEditingController();
  bool _isKid = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.profile != null) {
      _nameController.text = widget.profile!.name;
      _isKid = widget.profile!.isKid;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    final storage = ProfileStorage();
    if (widget.profile != null) {
      await storage.updateProfile(ProfileModel(
        id: widget.profile!.id,
        name: name,
        isKid: _isKid,
      ));
    } else {
      await storage.addProfile(ProfileModel(
        id: 'profile_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        isKid: _isKid,
      ));
    }
    setState(() => _saving = false);
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.profile != null ? 'Edit Profile' : 'Add Profile'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Profile Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Kids profile'),
              value: _isKid,
              onChanged: (v) => setState(() => _isKid = v ?? false),
              activeColor: AppColors.primaryRed,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
