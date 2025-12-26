import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/services/user_service.dart';
import 'package:bento_board/models/user.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  late Future<User?> _userFuture;

  void _showWalletModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => FutureBuilder<User?>(
        future: _userService.getCurrentUser(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data == null) {
            return const SizedBox.shrink();
          }
          return _WalletModal(
            userService: _userService,
            user: snapshot.data!,
          );
        },
      ),
    );
  }

  void _showFollowersModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => const _FollowersModal(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<User?>(
          future: _userFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: BentoColors.acidLime,
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return Center(
                child: Text(
                  'No user logged in',
                  style: context.textStyles.bodyMedium
                      ?.withColor(BentoColors.textGrey),
                ),
              );
            }

            final user = snapshot.data!;

            return SingleChildScrollView(
          padding: AppSpacing.paddingLg,
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _showChangeAvatarSheet(context, user.id),
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: BentoColors.acidLime,
                        shape: BoxShape.circle,
                        border: Border.all(color: BentoColors.cardSurface, width: 3),
                      ),
                      child: Center(
                        child: Text(user.avatar, style: const TextStyle(fontSize: 40)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: context.textStyles.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          user.role,
                          style: context.textStyles.bodySmall
                              ?.withColor(BentoColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
               GestureDetector(
                onTap: _showWalletModal,
                child: _BentoCard(
                  color: BentoColors.salmon,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.account_balance_wallet, color: Colors.black, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Wallet', style: context.textStyles.labelMedium?.withColor(Colors.black.withValues(alpha: 0.7))),
                            Text('${user.walletBalance} MZN', style: context.textStyles.titleLarge?.withColor(Colors.black)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Colors.black.withValues(alpha: 0.5)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                     onTap: () => _showEditProfileModal(context, user),
                      child: _BentoCard(
                        color: BentoColors.cardSurface,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: BentoColors.periwinkle
                                    .withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.person,
                                  color: BentoColors.periwinkle, size: 20),
                            ),
                            const Spacer(),
                            Text('Profile',
                                style: context.textStyles.titleMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: _showFollowersModal,
                      child: _BentoCard(
                        color: BentoColors.cardSurface,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: BentoColors.periwinkle.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.people, color: BentoColors.periwinkle, size: 20),
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: BentoColors.skyBlue,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${user.followersCount}',
                                      style: context.textStyles.labelSmall?.withColor(Colors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            Text('Followers', style: context.textStyles.titleMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BentoCard(
                color: BentoColors.cardSurface,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BentoColors.textGrey.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.settings, color: BentoColors.textGrey, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showSettingsModal(context),
                        child: Text('Settings',
                            style: context.textStyles.titleMedium),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _BentoCard(
                color: BentoColors.cardSurface,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BentoColors.textGrey.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.security, color: BentoColors.textGrey, size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _showSecurityModal(context),
                        child: Text('Security',
                            style: context.textStyles.titleMedium),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
               _BentoCard(
                color: Colors.red.withValues(alpha: 0.1),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BentoColors.errorRed.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.logout, color: BentoColors.errorRed, size: 20),
                    ),
                    const SizedBox(width: 16),
                       GestureDetector(
                     onTap: () => context.go('/'),
                      child: Text(
                        'Sign Out',
                        style: context.textStyles.titleMedium
                            ?.withColor(BentoColors.errorRed),
                      ),
                    ),
                  ],
                ),
              ),
             ],
           ),
         );
          },
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _userFuture = _userService.getCurrentUser();
  }

  void _showChangeAvatarSheet(BuildContext context, String userId) {
    final options = ['⚽', '🏃', '🛡️', '🧤', '⚡'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: BentoColors.deepCharcoal,
            borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: BentoColors.textGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              Text('Choose avatar',
                  style: context.textStyles.headlineSmall),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                children: options
                    .map(
                       (emoji) => GestureDetector(
                       onTap: () async {
                         await _userService.updateAvatar(userId, emoji);
                         if (!mounted) return;
                         Navigator.pop(context);
                         setState(() {
                           _userFuture = _userService.getCurrentUser();
                         });
                       },
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: BentoColors.cardSurface,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(emoji,
                                style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

   void _showEditProfileModal(BuildContext context, User user) {
    final nameController = TextEditingController(text: user.name);
    final roleController = TextEditingController(text: user.role);
    final locationController = TextEditingController(text: 'Skopje, MK');
    final contactController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: BentoColors.deepCharcoal,
              borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: BentoColors.textGrey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Edit profile', style: context.textStyles.headlineSmall),
                const SizedBox(height: 16),
                _ProfileTextField(
                  controller: nameController,
                  label: 'Name',
                  icon: Icons.person,
                ),
                const SizedBox(height: 12),
                _ProfileTextField(
                  controller: roleController,
                  label: 'Position you play',
                  icon: Icons.sports_soccer,
                ),
                const SizedBox(height: 12),
                _ProfileTextField(
                  controller: locationController,
                  label: 'Location',
                  icon: Icons.location_on,
                ),
                const SizedBox(height: 12),
                _ProfileTextField(
                  controller: contactController,
                  label: 'Contact (optional)',
                  icon: Icons.phone,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                     onPressed: () async {
                       await _userService.updateProfile(
                         userId: user.id,
                         name: nameController.text.trim(),
                         role: roleController.text.trim(),
                       );
                       if (!mounted) return;
                       Navigator.pop(context);
                       setState(() {
                         _userFuture = _userService.getCurrentUser();
                       });
                     },
                    child: Text('Save changes',
                        style: context.textStyles.labelLarge
                            ?.withColor(Colors.black)),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSettingsModal(BuildContext context) {
    bool pushNotifications = true;
    bool gameReminders = true;
    String language = 'English';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: BentoColors.deepCharcoal,
                borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: BentoColors.textGrey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Settings', style: context.textStyles.headlineSmall),
                  const SizedBox(height: 24),
                  Text('Notifications',
                      style: context.textStyles.titleMedium),
                  const SizedBox(height: 8),
                  SwitchListTile.adaptive(
                    value: pushNotifications,
                    activeColor: BentoColors.acidLime,
                    onChanged: (value) =>
                        setModalState(() => pushNotifications = value),
                    title: const Text('Push notifications'),
                    subtitle: const Text('Game invites and updates'),
                  ),
                  SwitchListTile.adaptive(
                    value: gameReminders,
                    activeColor: BentoColors.acidLime,
                    onChanged: (value) =>
                        setModalState(() => gameReminders = value),
                    title: const Text('Game reminders'),
                    subtitle: const Text('Remind me 1 hour before a match'),
                  ),
                  const SizedBox(height: 16),
                  Text('Language',
                      style: context.textStyles.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final option in ['English', 'Português', 'Español'])
                        ChoiceChip(
                          label: Text(option),
                          selected: language == option,
                          onSelected: (_) =>
                              setModalState(() => language = option),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Settings saved (local only in demo).'),
                          ),
                        );
                      },
                      child: Text('Save',
                          style: context.textStyles.labelLarge
                              ?.withColor(Colors.black)),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSecurityModal(BuildContext context) {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();
    bool twoFactor = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: const BoxDecoration(
                  color: BentoColors.deepCharcoal,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color:
                              BentoColors.textGrey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Security',
                          style: context.textStyles.headlineSmall),
                      const SizedBox(height: 16),
                      Text('Change password',
                          style: context.textStyles.titleMedium),
                      const SizedBox(height: 12),
                      _ProfileTextField(
                        controller: currentController,
                        label: 'Current password',
                        icon: Icons.lock_outline,
                        obscureText: true,
                      ),
                      const SizedBox(height: 12),
                      _ProfileTextField(
                        controller: newController,
                        label: 'New password',
                        icon: Icons.lock,
                        obscureText: true,
                      ),
                      const SizedBox(height: 12),
                      _ProfileTextField(
                        controller: confirmController,
                        label: 'Confirm new password',
                        icon: Icons.lock,
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile.adaptive(
                        value: twoFactor,
                        activeColor: BentoColors.acidLime,
                        onChanged: (value) =>
                            setModalState(() => twoFactor = value),
                        title: const Text('Two‑factor authentication'),
                        subtitle:
                            const Text('Add an extra layer of protection'),
                      ),
                      const SizedBox(height: 16),
                      Text('Legal',
                          style: context.textStyles.titleMedium),
                      const SizedBox(height: 8),
                      ListTile(
                        leading: const Icon(Icons.description,
                            color: BentoColors.textGrey),
                        title: const Text('Terms & Conditions'),
                        subtitle: const Text(
                            'Read how we protect your data and sessions.'),
                        onTap: () {},
                      ),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip,
                            color: BentoColors.textGrey),
                        title: const Text('Privacy Policy'),
                        subtitle: const Text(
                            'Understand how your information is used.'),
                        onTap: () {},
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Security preferences updated (demo only).'),
                              ),
                            );
                          },
                          child: Text('Save',
                              style: context.textStyles.labelLarge
                                  ?.withColor(Colors.black)),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;

  const _Badge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: BentoColors.cardSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: context.textStyles.labelSmall?.withColor(BentoColors.textWhite),
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  final Widget child;
  final Color color;

  const _BentoCard({required this.child, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
      ),
      child: child,
    );
  }
}

class _ProfileTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;

  const _ProfileTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: context.textStyles.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: BentoColors.textGrey, size: 20),
        filled: true,
        fillColor: BentoColors.cardSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _WalletModal extends StatefulWidget {
  final UserService userService;
  final User user;

  const _WalletModal({required this.userService, required this.user});

  @override
  State<_WalletModal> createState() => _WalletModalState();
}

class _WalletModalState extends State<_WalletModal> {
  final _amountController = TextEditingController();
  String _selectedMethod = 'Card';
  String _cardNumber = '**** 4242';
 
  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _addFunds() {
    final amount = int.tryParse(_amountController.text);
    if (amount != null && amount > 0) {
      widget.userService.updateWallet(widget.user.id, amount).then((_) {
        if (mounted) {
          Navigator.pop(context);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: BentoColors.deepCharcoal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: BentoColors.textGrey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('My Wallet', style: context.textStyles.headlineSmall),
              IconButton(
                icon: const Icon(Icons.close, color: BentoColors.textGrey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: BentoColors.salmon,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL BALANCE',
                  style: context.textStyles.labelSmall
                      ?.withColor(Colors.black.withValues(alpha: 0.6)),
                ),
                const SizedBox(height: 8),
                 Text(
                   '${user.walletBalance}.00 MZN',
                  style: context.textStyles.headlineMedium
                      ?.withColor(Colors.black),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.credit_card,
                        color: Colors.black, size: 18),
                    const SizedBox(width: 8),
                    Text('**** 4242',
                        style: context.textStyles.bodyMedium
                            ?.withColor(Colors.black)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Payment method',
              style: context.textStyles.titleMedium
                  ?.withColor(Colors.white)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final method in ['Card', 'Mpesa', 'eMola'])
                ChoiceChip(
                  label: Text(method),
                  selected: _selectedMethod == method,
                  onSelected: (_) {
                    setState(() => _selectedMethod = method);
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_selectedMethod == 'Card') ...[
            TextField(
              onChanged: (value) => _cardNumber = value,
              keyboardType: TextInputType.number,
              style: context.textStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: 'Card number',
                hintStyle: context.textStyles.bodyMedium
                    ?.withColor(BentoColors.textGrey),
                filled: true,
                fillColor: BentoColors.cardSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            TextField(
              keyboardType: TextInputType.phone,
              style: context.textStyles.bodyMedium,
              decoration: InputDecoration(
                hintText: _selectedMethod == 'Mpesa'
                    ? 'Mpesa number'
                    : 'eMola number',
                hintStyle: context.textStyles.bodyMedium
                    ?.withColor(BentoColors.textGrey),
                filled: true,
                fillColor: BentoColors.cardSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            style: context.textStyles.bodyMedium,
            decoration: InputDecoration(
              hintText: 'Enter amount',
              hintStyle: context.textStyles.bodyMedium
                  ?.withColor(BentoColors.textGrey),
              filled: true,
              fillColor: BentoColors.cardSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20, vertical: 16),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _addFunds,
              child: Text('Add Funds',
                  style: context.textStyles.labelLarge
                      ?.withColor(Colors.black)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _FollowersModal extends StatelessWidget {
  const _FollowersModal();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<User>>(
      future: UserService().getNearbyPlayers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: BentoColors.acidLime,
            ),
          );
        }

        final followers = snapshot.data ?? [];

        return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: BentoColors.deepCharcoal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: BentoColors.textGrey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text('Followers', style: context.textStyles.headlineSmall),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: followers.length,
              itemBuilder: (context, index) {
                final follower = followers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: BentoColors.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: const BoxDecoration(
                          color: BentoColors.acidLime,
                          shape: BoxShape.circle,
                        ),
                        child: Center(child: Text(follower.avatar, style: const TextStyle(fontSize: 24))),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(follower.name, style: context.textStyles.titleMedium),
                            Text(follower.role, style: context.textStyles.bodySmall),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: BentoColors.deepCharcoal,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text('Following', style: context.textStyles.labelSmall),
                      ),
                    ],
                  ),
                );
              },
            ),
           ),
         ],
       ),
     );
      },
    );
  }
}
