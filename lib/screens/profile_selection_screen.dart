import 'package:flutter/material.dart';
import 'package:popcornhub/theme/app_theme.dart';
import 'package:popcornhub/models/profile_model.dart';
import 'package:popcornhub/services/profile_storage.dart';
import 'package:popcornhub/screens/profile_screen.dart';

class ProfileSelectionScreen extends StatefulWidget {
  final VoidCallback onProfileSelected;

  const ProfileSelectionScreen({super.key, required this.onProfileSelected});

  @override
  State<ProfileSelectionScreen> createState() => _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState extends State<ProfileSelectionScreen> {
  final _storage = ProfileStorage();
  List<ProfileModel> _profiles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await _storage.getProfiles();
    setState(() {
      _profiles = list;
      _loading = false;
    });
  }

  Future<void> _selectProfile(ProfileModel profile) async {
    await _storage.setSelectedProfileId(profile.id);
    widget.onProfileSelected();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          "Who's watching?",
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black87),
            onPressed: () {},
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.75,
                        crossAxisSpacing: 24,
                        mainAxisSpacing: 24,
                      ),
                      itemCount: _profiles.length + 1,
                      itemBuilder: (context, index) {
                        if (index == _profiles.length) {
                          return _AddProfileTile(onAdded: _load);
                        }
                        final profile = _profiles[index];
                        return _ProfileAvatar(
                          profile: profile,
                          onTap: () => _selectProfile(profile),
                        );
                      },
                    ),
                  ),
                ),
                const _SignedInIndicator(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ManageProfilesScreen(
                              profiles: _profiles,
                              onChanged: _load,
                            ),
                          ),
                        );
                        setState(() {});
                        _load();
                      },
                      child: const Text(
                        'MANAGE PROFILES',
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final ProfileModel profile;
  final VoidCallback onTap;

  const _ProfileAvatar({required this.profile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.grey.shade300,
            child: Icon(
              profile.isKid ? Icons.child_care : Icons.person,
              size: 48,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            profile.name,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _AddProfileTile extends StatelessWidget {
  final VoidCallback onAdded;

  const _AddProfileTile({required this.onAdded});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddProfileScreen(onSaved: () {
              Navigator.pop(context);
              onAdded();
            }),
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.grey.shade200,
            child: Icon(
              Icons.add,
              size: 48,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add Profile',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.black87,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SignedInIndicator extends StatelessWidget {
  const _SignedInIndicator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle, color: Colors.green.shade600, size: 20),
          const SizedBox(width: 8),
          Text(
            'Signed in',
            style: TextStyle(
              color: Colors.grey.shade700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
