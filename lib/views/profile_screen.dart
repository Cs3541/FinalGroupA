import '/models/account_info.dart';
import 'package:flutter/material.dart';
import '../presenters/auth_presenter.dart';
import '../notifications/notification_pool.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthPresenter _presenter = AuthPresenter();
  late Future<AccountInfo?> _accountInfoFuture;
  

  void initState() {
    super.initState();
    _accountInfoFuture = _presenter.getAccountInfo();
  }

  void _refreshProfile() {
    setState(() {
      _accountInfoFuture = _presenter.getAccountInfo();
    });
  }

  void _logout() async {
    final navigator = Navigator.of(context);
    await _presenter.logout();
    navigator.popUntil((route) => route.isFirst);
  }

  Future<void> _updateTheme(ThemeOption option) async {
    final error = await _presenter.updateTheme(option);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      _refreshProfile();
    }
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Credits'),
          content: const Text(
            "AI Job Impact & Salary Dataset owned by Shreyash Gade\nSoftware Engineer Jobs & Salaries 2024 owned by Emre Öksüz\nTeam Awesome composed of:\nSofia Sinogas\nKevin Beyer\nSamuel Draeger\nAJ Majerus\nAnnie Klyn" ,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditDialog(AccountInfo? currentInfo) async{
    final nameController = TextEditingController(text: currentInfo?.name ?? '');
    DateTime birthday = currentInfo?.birthday ?? DateTime(2000);
    final updatedInfo = await showDialog<AccountInfo>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final ready = nameController.text.trim().isNotEmpty;

            return AlertDialog(
              title: const Text('Edit Profile'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                      onChanged: (_) => setDialogState(() {}),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Birthday'),
                      subtitle: Text(
                          '${birthday.month}/${birthday.day}/${birthday.year}'),
                      trailing: const Icon(Icons.calendar_today, size: 18),
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: birthday,
                          firstDate: DateTime(1900),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setDialogState(() => birthday = picked);
                        }
                      },
                    ),
                  
            
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: ready
                      ? () => Navigator.pop(
                            dialogContext,
                            AccountInfo(
                              name: nameController.text.trim(),
                              birthday: birthday,
    
                            ),
                          )
                      : null,
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (updatedInfo == null || !mounted) return;

    final error = await _presenter.updateAccountInfo(updatedInfo);
    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      _refreshProfile();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated!')),
      );
    }
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: onTap != null ? const Icon(Icons.edit, size: 18) : null,
        onTap: onTap
      ),
    );
  }

  Widget _buildThemeCard(ThemeOption currentTheme) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.palette_outlined),
                SizedBox(width: 12),
                Text(
                  'App Theme',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ThemeOption.values.map((option) {
                final isSelected = option == currentTheme;
                return ChoiceChip(
                  label: Text(option.label),  
                  selected: isSelected,
                  avatar: CircleAvatar(
                    backgroundColor: option.seedColor,
                    radius: 10,
                  ),
                  onSelected: (_) => _updateTheme(option),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  @override
   Widget build(BuildContext context) {
    final email = _presenter.getCurrentUserEmail() ?? 'Unknown User';
    final colorScheme = Theme.of(context).colorScheme;
    return FutureBuilder<AccountInfo?>(
      future: _accountInfoFuture,
      builder: (context, snapshot) {
        final info = snapshot.data;
        final currentTheme = info?.theme ?? ThemeOption.dark;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            automaticallyImplyLeading: true,
            title: const Row(
              children: [
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Profile',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              if (snapshot.connectionState != ConnectionState.waiting)
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit Profile',
                  onPressed: () => _showEditDialog(info),
                ),
            ],
          ),
          body: snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: colorScheme.primaryContainer,
                        child:
                            Icon(Icons.person, size: 50, color: colorScheme.onPrimaryContainer),
                      ),
                      const SizedBox(height: 24),
                      _buildInfoCard(
                        icon: Icons.person_outline,
                        title: 'Name',
                        subtitle: info?.name.isNotEmpty == true
                            ? info!.name
                            : 'Not set',
                      ),
                      _buildInfoCard(
                        icon: Icons.email,
                        title: 'Email',
                        subtitle: email,
                      ),
                      _buildInfoCard(
                        icon: Icons.cake_outlined,
                        title: 'Birthday',
                        subtitle: info != null
                            ? '${info.birthday.month}/${info.birthday.day}/${info.birthday.year}'
                            : 'Not set',
                      ),
                      _buildThemeCard(currentTheme),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => _showInfoDialog(context),
                        child: const Text('Credits'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          backgroundColor: colorScheme.primaryContainer,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: _logout,
                        icon: const Icon(Icons.logout),
                        label: const Text('Logout'),
                        style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        backgroundColor: colorScheme.errorContainer,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
