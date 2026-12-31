import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/section_header.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late String _nativeLanguage;
  late String _learningGoal;
  late String _targetLevel;
  late int _dailyGoal;
  late bool _reminderEnabled;
  late int _reminderHour;
  late int _reminderMinute;
  bool _saving = false;

  static const List<String> _languages = <String>[
    'English',
    'Tamil',
    'Hindi',
    'Malayalam',
    'Telugu',
    'Kannada',
    'Spanish',
    'French',
    'Arabic',
    'Other',
  ];

  static const List<String> _goals = <String>[
    'Fluent Speaking',
    'Career & Interviews',
    'Daily Conversation',
    'Academic English',
    'Travel & Hospitality',
  ];

  @override
  void initState() {
    super.initState();
    final p = widget.appState.progress;
    _nameController = TextEditingController(text: p.learnerName);
    _bioController = TextEditingController(text: p.bio);
    _nativeLanguage =
        _languages.contains(p.nativeLanguage) ? p.nativeLanguage : 'English';
    _learningGoal =
        _goals.contains(p.learningGoal) ? p.learningGoal : _goals.first;
    _targetLevel = p.targetLevel;
    _dailyGoal = p.dailyXpGoal;
    _reminderEnabled = p.reminderEnabled;
    _reminderHour = p.reminderHour;
    _reminderMinute = p.reminderMinute;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final chars = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return chars.isEmpty ? 'CL' : chars;
  }

  String _formatTime(int h, int m) {
    final mm = m.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12:$mm $period';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _reminderHour, minute: _reminderMinute),
    );
    if (picked != null) {
      setState(() {
        _reminderHour = picked.hour;
        _reminderMinute = picked.minute;
      });
    }
  }

  Future<void> _openChangePasswordDialog() async {
    final controller = TextEditingController();
    final confirmController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final newPassword = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change password'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: controller,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New password',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (v) => (v ?? '').length >= 6
                      ? null
                      : 'At least 6 characters required',
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm new password',
                    prefixIcon: Icon(Icons.verified_user_outlined),
                  ),
                  validator: (v) =>
                      v == controller.text ? null : 'Passwords do not match',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.of(dialogContext).pop(controller.text);
                }
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    confirmController.dispose();

    if (newPassword == null || !mounted) return;
    final res = await widget.appState.changePassword(newPassword: newPassword);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.success
              ? 'Password updated successfully!'
              : (res.errorMessage ?? 'Could not update password.'),
        ),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    await widget.appState.updateProfileDetails(
      name: _nameController.text,
      bio: _bioController.text,
      nativeLanguage: _nativeLanguage,
      learningGoal: _learningGoal,
    );
    await widget.appState.setTargetLevel(_targetLevel);
    await widget.appState.setDailyXpGoal(_dailyGoal);
    await widget.appState.setReminderEnabled(_reminderEnabled);
    await widget.appState.setReminderTime(_reminderHour, _reminderMinute);

    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile & account settings saved!')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasEmail = widget.appState.userEmail.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profile & Settings',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            GradientCard(
              gradient: AppTheme.heroGradient,
              shadowColor: AppTheme.primarySeed,
              padding: const EdgeInsets.all(18),
              borderRadius: 24,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    child: Text(
                      _initials(_nameController.text),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 21,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nameController.text.trim().isEmpty
                              ? 'Learner'
                              : _nameController.text.trim(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasEmail
                              ? widget.appState.userEmail
                              : 'Guest session',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Personal Details'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) => (v ?? '').trim().length >= 2
                          ? null
                          : 'Enter at least 2 characters',
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _bioController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Short bio / learning note',
                        hintText: 'e.g. Practicing for interviews & daily confidence',
                        prefixIcon: Icon(Icons.edit_note_rounded),
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _nativeLanguage,
                      decoration: const InputDecoration(
                        labelText: 'Native language',
                        prefixIcon: Icon(Icons.translate_rounded),
                      ),
                      items: _languages
                          .map(
                            (lang) => DropdownMenuItem<String>(
                              value: lang,
                              child: Text(lang),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _nativeLanguage = value);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Learning Preferences'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Primary Goal',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _goals.map((goal) {
                        return ChoiceChip(
                          label: Text(goal),
                          selected: _learningGoal == goal,
                          onSelected: (_) =>
                              setState(() => _learningGoal = goal),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Target CEFR Level',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: CefrLevel.all.map((lvl) {
                        return ChoiceChip(
                          label: Text(lvl),
                          selected: _targetLevel == lvl,
                          onSelected: (_) =>
                              setState(() => _targetLevel = lvl),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Daily XP Goal',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        Text(
                          '$_dailyGoal XP',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _dailyGoal.toDouble().clamp(20, 200),
                      min: 20,
                      max: 200,
                      divisions: 18,
                      label: '$_dailyGoal XP',
                      onChanged: (v) => setState(() => _dailyGoal = v.round()),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Account Settings'),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.mail_outline_rounded,
                          color: scheme.primary),
                      title: const Text(
                        'Email address',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        hasEmail
                            ? widget.appState.userEmail
                            : 'Not linked (Guest mode)',
                      ),
                    ),
                    const Divider(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _reminderEnabled,
                      onChanged: (v) => setState(() => _reminderEnabled = v),
                      title: const Text(
                        'Daily practice reminder',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        _reminderEnabled
                            ? 'Scheduled for ${_formatTime(_reminderHour, _reminderMinute)}'
                            : 'Reminders disabled',
                      ),
                    ),
                    if (_reminderEnabled)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _pickTime,
                          icon: const Icon(Icons.alarm_rounded, size: 18),
                          label: Text(
                            'Change time (${_formatTime(_reminderHour, _reminderMinute)})',
                          ),
                        ),
                      ),
                    if (hasEmail) ...[
                      const Divider(height: 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: _openChangePasswordDialog,
                          icon: const Icon(Icons.lock_reset_rounded, size: 18),
                          label: const Text('Change Password'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _saving ? null : _saveChanges,
                icon: const Icon(Icons.save_rounded),
                label: Text(_saving ? 'Saving...' : 'Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
