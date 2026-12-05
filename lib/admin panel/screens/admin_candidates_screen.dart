import 'package:flutter/material.dart';
import '../widgets/admin_panel_widgets.dart';
import '../../services/admin_service.dart';
import '../models/admin_models.dart';

class AdminCandidatesScreen extends StatefulWidget {
  const AdminCandidatesScreen({super.key});

  @override
  State<AdminCandidatesScreen> createState() => _AdminCandidatesScreenState();
}

class _AdminCandidatesScreenState extends State<AdminCandidatesScreen> {
  final AdminService _adminService = AdminService();
  bool _loading = true;
  String? _loadError;
  List<AdminListItem> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await _adminService.getAdminCandidates();
      if (!mounted) return;
      setState(() {
        _items = rows.map((row) {
          final candidateId = row['candidateId']?.toString();
          final uniqueCode = row['uniqueCode']?.toString();
          final String displayId = candidateId != null && candidateId.isNotEmpty
              ? candidateId
              : uniqueCode != null && uniqueCode.isNotEmpty
                  ? uniqueCode
                  : (row['candidateCode']?.toString() ??
                      row['id']?.toString() ??
                      'Candidate');

          return AdminListItem(
            title: row['fullName']?.toString() ??
                row['name']?.toString() ??
                'Candidate',
            subtitle: displayId,
            status: row['status']?.toString() ?? 'Unknown',
            avatarUrl: _candidatePhotoUrl(row),
            meta: [
              if (candidateId != null &&
                  candidateId.isNotEmpty &&
                  uniqueCode != null &&
                  uniqueCode.isNotEmpty)
                'Code: $uniqueCode',
              row['country']?.toString() ??
                  row['nationality']?.toString() ??
                  row['phone']?.toString() ??
                  '',
            ].where((value) => value.isNotEmpty).join(' • '),
          );
        }).toList(growable: false);
        _loadError = null;
        _loading = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _items = const [];
        _loadError = err.toString();
        _loading = false;
      });
    }
  }

  String? _candidatePhotoUrl(Map<String, dynamic> row) {
    for (final key in const [
      'photoUrl',
      'profilePhotoUrl',
      'profilePhoto',
      'avatarUrl',
      'imageUrl',
      'photo',
    ]) {
      final value = row[key]?.toString().trim();
      if (value != null && value.isNotEmpty) {
        final uri = Uri.tryParse(value);
        if (uri != null &&
            (uri.scheme == 'https' || uri.scheme == 'http') &&
            uri.host.isNotEmpty) {
          return value;
        }
      }
    }
    final documents = row['documents'];
    if (documents is Map) {
      final value = documents['passportPhoto']?.toString().trim();
      final uri = value == null ? null : Uri.tryParse(value);
      if (uri != null &&
          (uri.scheme == 'https' || uri.scheme == 'http') &&
          uri.host.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  Widget _candidateAvatar(AdminListItem item) {
    final imageUrl = item.avatarUrl;
    if (imageUrl == null) return _avatarPlaceholder();
    return ClipOval(
      child: Image.network(
        imageUrl,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _avatarPlaceholder(),
      ),
    );
  }

  Widget _avatarPlaceholder() => CircleAvatar(
        radius: 26,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        child: Icon(Icons.person_outline,
            color: Theme.of(context).colorScheme.onSurfaceVariant),
      );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Candidate Management',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text('Register, verify, suspend, and manage candidate workflows.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Candidate operations',
            children: [
              ListTile(
                title: const Text('Register Candidate'),
                subtitle: const Text('Continue a registration flow'),
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () => Navigator.pushNamed(context, '/candidate-form'),
              ),
              ListTile(
                title: const Text('Verify Candidate'),
                subtitle: const Text('Review verification signals'),
                trailing: const Icon(Icons.verified_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/candidates'),
              ),
              ListTile(
                title: const Text('Suspend / Activate Candidate'),
                subtitle: const Text('Switch marketplace eligibility'),
                trailing: const Icon(Icons.pause_circle_outline),
                onTap: () => Navigator.pushNamed(context, '/admin/marketplace'),
              ),
              ListTile(
                title: const Text('Candidate timeline & documents'),
                subtitle: const Text('Open live review data'),
                trailing: const Icon(Icons.timeline_outlined),
                onTap: () => Navigator.pushNamed(context, '/admin/candidates'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Active candidates',
            children: _loading
                ? [
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  ]
                : _items.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(_loadError == null
                              ? 'No candidate records are available.'
                              : 'Could not load candidate records: $_loadError'),
                        )
                      ]
                    : _items
                        .map((item) => ListTile(
                              leading: _candidateAvatar(item),
                              title: Text(item.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text('${item.subtitle} • ${item.meta}'),
                              trailing: AdminStatusPill(
                                  label: item.status,
                                  color: Theme.of(context).colorScheme.primary),
                            ))
                        .toList(),
          ),
        ],
      ),
    );
  }
}
