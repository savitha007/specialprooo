import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import '../widgets/responsive_page_body.dart';

/// Private Child Support Profile stored under `users/{uid}/private/child_profile`.
class ChildSupportProfileScreen extends StatefulWidget {
  const ChildSupportProfileScreen({
    super.key,
    required this.userId,
    this.firestore,
  });

  final String userId;
  final FirebaseFirestore? firestore;

  @override
  State<ChildSupportProfileScreen> createState() =>
      _ChildSupportProfileScreenState();
}

class _ChildSupportProfileScreenState extends State<ChildSupportProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _interestsController = TextEditingController();

  String _ageGroup = '6–10 yrs';
  final Set<String> _selectedNeeds = {};
  final Set<String> _selectedServices = {};
  bool _isLoading = true;
  bool _isSaving = false;

  static const _ageGroups = [
    '0–2 yrs',
    '3–5 yrs',
    '6–10 yrs',
    '11–16 yrs',
    '17+ yrs',
  ];
  static const _supportNeedsOptions = [
    'Speech & Communication',
    'Sensory Support',
    'Motor / Mobility',
    'Learning / IEP',
    'Social & Behavioral',
    'Daily Living Skills',
  ];
  static const _preferredServiceOptions = [
    'Speech Therapy',
    'Occupational Therapy',
    'Physical Therapy',
    'Special Schools',
    'Support Groups',
    'Online Sessions',
  ];

  DocumentReference<Map<String, dynamic>> get _docRef =>
      (widget.firestore ?? FirebaseFirestore.instance)
          .collection('users')
          .doc(widget.userId)
          .collection('private')
          .doc('child_profile');

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _interestsController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final snapshot = await _docRef.get();
      final data = snapshot.data();
      if (data != null && mounted) {
        _nameController.text = (data['name'] as String?) ?? '';
        _interestsController.text = (data['interests'] as String?) ?? '';
        final age = data['ageGroup'] as String?;
        if (age != null && _ageGroups.contains(age)) _ageGroup = age;
        final needs = data['supportNeeds'];
        if (needs is List) {
          _selectedNeeds.addAll(needs.map((e) => e.toString()));
        }
        final services = data['preferredServices'];
        if (services is List) {
          _selectedServices.addAll(services.map((e) => e.toString()));
        }
      }
    } catch (_) {
      // Allow editing even if offline or before Firestore is configured.
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      await _docRef.set({
        'ownerUid': widget.userId,
        'name': _nameController.text.trim(),
        'ageGroup': _ageGroup,
        'supportNeeds': _selectedNeeds.toList(),
        'interests': _interestsController.text.trim(),
        'preferredServices': _selectedServices.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Child support profile saved privately.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save profile right now. Please try again.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Child Support Profile')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: ResponsivePageBody(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(Icons.lock_outline),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'This profile is private and accessible only to your signed-in account.',
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Child’s name or nickname',
                          prefixIcon: Icon(Icons.child_care),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter a name or nickname'
                            : null,
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      DropdownButtonFormField<String>(
                        initialValue: _ageGroup,
                        decoration: const InputDecoration(
                          labelText: 'Age group',
                          prefixIcon: Icon(Icons.cake_outlined),
                        ),
                        items: _ageGroups
                            .map(
                              (age) => DropdownMenuItem(
                                value: age,
                                child: Text(age),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) setState(() => _ageGroup = value);
                        },
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      Text(
                        'Support Needs',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final need in _supportNeedsOptions)
                            FilterChip(
                              label: Text(need),
                              selected: _selectedNeeds.contains(need),
                              onSelected: (selected) => setState(() {
                                if (selected) {
                                  _selectedNeeds.add(need);
                                } else {
                                  _selectedNeeds.remove(need);
                                }
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      TextFormField(
                        controller: _interestsController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Interests & strengths',
                          hintText:
                              'e.g., music, drawing, water play, puzzles...',
                        ),
                      ),
                      const SizedBox(height: AppTokens.spaceMd),
                      Text(
                        'Preferred Services',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final service in _preferredServiceOptions)
                            FilterChip(
                              label: Text(service),
                              selected: _selectedServices.contains(service),
                              onSelected: (selected) => setState(() {
                                if (selected) {
                                  _selectedServices.add(service);
                                } else {
                                  _selectedServices.remove(service);
                                }
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.spaceLg),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : _saveProfile,
                          icon: const Icon(Icons.save_outlined),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Save Private Profile',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
