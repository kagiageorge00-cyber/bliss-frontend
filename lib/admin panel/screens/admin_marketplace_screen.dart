import 'package:flutter/material.dart';
import 'package:bliss_mobile/services/admin_service.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';
import '../widgets/admin_panel_widgets.dart';

class AdminMarketplaceScreen extends StatefulWidget {
  const AdminMarketplaceScreen({super.key});

  @override
  State<AdminMarketplaceScreen> createState() => _AdminMarketplaceScreenState();
}

class _AdminMarketplaceScreenState extends State<AdminMarketplaceScreen> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _searchController = TextEditingController();
  final AdminService _adminService = AdminService();
  bool _posting = false;
  bool _searchingCandidates = false;
  bool _savingCandidate = false;
  String? _searchError;
  List<Map<String, dynamic>> _searchResults = [];
  Map<String, dynamic>? _editingCandidate;
  final _editJobPositionController = TextEditingController();
  final _editDestinationCountryController = TextEditingController();
  final _editExpectedSalaryController = TextEditingController();
  final _editAvailabilityStatusController = TextEditingController();
  final _editVerificationBadgeController = TextEditingController();
  final _editIntroductionVideoUrlController = TextEditingController();
  String _editStatus = 'available';
  bool _editIsVerified = false;
  bool _editPassportReady = false;
  bool _editMedicalVerified = false;
  bool _editReadyToRelocate = false;

  static const _statusOptions = [
    'available',
    'in_process',
    'deployed',
    'approved',
    'rejected',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    _editJobPositionController.dispose();
    _editDestinationCountryController.dispose();
    _editExpectedSalaryController.dispose();
    _editAvailabilityStatusController.dispose();
    _editVerificationBadgeController.dispose();
    super.dispose();
  }

  Future<void> _postJob() async {
    if (_titleController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty ||
        _descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please complete the job details before posting.')),
      );
      return;
    }

    setState(() => _posting = true);
    try {
      final job = await StaffApiService.postMarketplaceJob(jobData: {
        'title': _titleController.text.trim(),
        'location': _locationController.text.trim(),
        'description': _descriptionController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Job posted successfully: ${job['jobId'] ?? job['title']}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to post job: $error')),
      );
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  Future<void> _searchCandidates() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _searchError = 'Enter a candidate name, ID, email or phone to search.';
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _searchingCandidates = true;
      _searchError = null;
      _searchResults = [];
    });

    try {
      final results =
          await _adminService.searchMarketplaceCandidates(query: query);
      if (!mounted) return;
      setState(() {
        _searchResults = results;
        if (results.isEmpty) {
          _searchError = 'No marketplace candidates matched that search.';
        }
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _searchError = 'Search failed: $err';
      });
    } finally {
      if (mounted) {
        setState(() {
          _searchingCandidates = false;
        });
      }
    }
  }

  void _openEditCandidateDialog(Map<String, dynamic> candidate) {
    _editingCandidate = candidate;
    _editStatus = candidate['status']?.toString() ?? 'available';
    _editJobPositionController.text =
        candidate['jobPosition']?.toString() ?? '';
    _editDestinationCountryController.text =
        candidate['destinationCountry']?.toString() ?? '';
    _editExpectedSalaryController.text =
        candidate['expectedSalary']?.toString() ?? '';
    _editAvailabilityStatusController.text =
        candidate['availabilityStatus']?.toString() ?? '';
    _editVerificationBadgeController.text =
        candidate['verificationBadge']?.toString() ?? '';
    _editIntroductionVideoUrlController.text =
        candidate['introductionVideoUrl']?.toString() ??
            candidate['videoUrl']?.toString() ??
            '';
    _editIntroductionVideoUrlController.text =
        candidate['introductionVideoUrl']?.toString() ??
            candidate['videoUrl']?.toString() ??
            '';
    _editIsVerified = candidate['isVerified'] == true ||
        candidate['verified'] == true ||
        '${candidate['isVerified']}' == 'true';
    _editPassportReady = candidate['passportReady'] == true ||
        '${candidate['passportReady']}' == 'true';
    _editMedicalVerified = candidate['medicalVerified'] == true ||
        '${candidate['medicalVerified']}' == 'true';
    _editReadyToRelocate = candidate['readyToRelocate'] == true ||
        '${candidate['readyToRelocate']}' == 'true';

    showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, dialogSetState) {
            return AlertDialog(
              title: const Text('Edit Marketplace Candidate'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _editStatus,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: _statusOptions
                          .map((status) => DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              ))
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          dialogSetState(() {
                            _editStatus = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editJobPositionController,
                      decoration: const InputDecoration(
                        labelText: 'Job position',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editDestinationCountryController,
                      decoration: const InputDecoration(
                        labelText: 'Destination country',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editExpectedSalaryController,
                      decoration: const InputDecoration(
                        labelText: 'Expected salary',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editAvailabilityStatusController,
                      decoration: const InputDecoration(
                        labelText: 'Availability status',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editVerificationBadgeController,
                      decoration: const InputDecoration(
                        labelText: 'Verification badge',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _editIntroductionVideoUrlController,
                      decoration: const InputDecoration(
                        labelText: 'Introduction video URL',
                        hintText: 'https://...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Is verified'),
                      value: _editIsVerified,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editIsVerified = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Passport ready'),
                      value: _editPassportReady,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editPassportReady = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Medical verified'),
                      value: _editMedicalVerified,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editMedicalVerified = value;
                        });
                      },
                    ),
                    SwitchListTile(
                      title: const Text('Ready to relocate'),
                      value: _editReadyToRelocate,
                      onChanged: (value) {
                        dialogSetState(() {
                          _editReadyToRelocate = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: _savingCandidate
                      ? null
                      : () async {
                          Navigator.pop(context);
                          await _saveCandidateEdits();
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveCandidateEdits() async {
    if (_editingCandidate == null) return;

    final candidateId = _editingCandidate!['_id']?.toString() ??
        _editingCandidate!['uniqueCode']?.toString() ??
        _editingCandidate!['candidateId']?.toString();
    if (candidateId == null || candidateId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Candidate identifier is missing.')),
      );
      return;
    }

    setState(() {
      _savingCandidate = true;
    });

    try {
      final body = {
        'status': _editStatus,
        'jobPosition': _editJobPositionController.text.trim(),
        'destinationCountry': _editDestinationCountryController.text.trim(),
        'expectedSalary': _editExpectedSalaryController.text.trim(),
        'availabilityStatus': _editAvailabilityStatusController.text.trim(),
        'verificationBadge': _editVerificationBadgeController.text.trim(),
        'introductionVideoUrl': _editIntroductionVideoUrlController.text.trim(),
        'videoUrl': _editIntroductionVideoUrlController.text.trim(),
        'isVerified': _editIsVerified,
        'passportReady': _editPassportReady,
        'medicalVerified': _editMedicalVerified,
        'readyToRelocate': _editReadyToRelocate,
      }..removeWhere((key, value) => value.toString().isEmpty);

      final response =
          await _adminService.updateMarketplaceCandidate(candidateId, body);
      if (!mounted) return;

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Candidate marketplace updated successfully.')),
        );
        await _searchCandidates();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Update failed: ${response['error'] ?? 'Unknown error'}')),
        );
      }
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to update candidate: $err')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingCandidate = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Marketplace Administration',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(
              'Supervise candidate and employer marketplace listings, partner offers, and recruitment channels.',
              style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Exact candidate marketplace',
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        labelText: 'Search candidate marketplace',
                        hintText: 'Name, ID, email or phone',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _searchingCandidates ? null : _searchCandidates,
                    child: _searchingCandidates
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Search'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_searchError != null)
                Text(_searchError!, style: const TextStyle(color: Colors.red)),
              if (_searchResults.isEmpty && _searchError == null)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Search for an exact candidate marketplace record and edit marketplace fields directly.',
                  ),
                ),
              ..._searchResults.map((candidate) {
                final name = candidate['fullName']?.toString() ??
                    candidate['name']?.toString() ??
                    'Unknown candidate';
                final code = candidate['uniqueCode']?.toString() ??
                    candidate['candidateId']?.toString() ??
                    '';
                final hasVideo = (candidate['introductionVideoUrl']?.toString().isNotEmpty == true) ||
                    (candidate['videoUrl']?.toString().isNotEmpty == true);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(name),
                    subtitle: Text(
                        'Code: $code • Status: ${candidate['status'] ?? 'N/A'} • Video: ${hasVideo ? 'present' : 'missing'}'),
                    trailing: TextButton(
                      onPressed: () => _openEditCandidateDialog(candidate),
                      child: const Text('Edit'),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 16),
          AdminSectionCard(
            title: 'Post to global marketplace',
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Job title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Job description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _posting ? null : _postJob,
                  icon: const Icon(Icons.public_outlined),
                  label: Text(_posting
                      ? 'Posting...'
                      : 'Publish to Global Marketplace'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
