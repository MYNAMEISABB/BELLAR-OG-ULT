import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/services/user_service.dart';
import 'package:bento_board/models/user.dart';

/// Step shown right after the first successful SMS login.
/// Lets the user complete their profile (name, position, avatar) before
  /// entering the main app.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen>
    with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();

  late Future<User?> _userFuture;
  String _selectedAvatar = '⚽';
  bool _isSaving = false;
  late AnimationController _animController;
  late Animation<double> _fadeScaleAnimation;

  @override
  void initState() {
    super.initState();
    _userFuture = _userService.getCurrentUser();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeScaleAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );

    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(User user) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      await _userService.updateProfile(
        userId: user.id,
        name: _nameController.text.trim(),
        role: _roleController.text.trim(),
      );
      await _userService.updateAvatar(user.id, _selectedAvatar);

      if (!mounted) return;
      context.go('/explore');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível salvar o perfil. Tente novamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BentoColors.deepCharcoal,
      body: SafeArea(
        child: FutureBuilder<User?>(
          future: _userFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: BentoColors.acidLime),
              );
            }

            final user = snapshot.data;
            if (user == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: BentoColors.errorRed),
                    const SizedBox(height: 12),
                    Text(
                      'Não encontramos o seu utilizador. Tente fazer login novamente.',
                      textAlign: TextAlign.center,
                      style: context.textStyles.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/login'),
                      child: Text(
                        'Voltar ao login',
                        style: context.textStyles.labelLarge
                            ?.withColor(Colors.black),
                      ),
                    ),
                  ],
                ),
              );
            }

            // Pré‑preenche com valores defaults/mínimos
            _nameController.text =
                _nameController.text.isEmpty ? user.name : _nameController.text;
            _roleController.text = _roleController.text.isEmpty
                ? (user.role.isNotEmpty && user.role != 'PLAYER'
                    ? user.role
                    : 'Atacante')
                : _roleController.text;
            _selectedAvatar = user.avatar.isNotEmpty ? user.avatar : _selectedAvatar;

            final avatars = ['⚽', '🏃', '🛡️', '🧤', '⚡'];

            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: BentoColors.textGrey),
                        onPressed: () => context.go('/explore'),
                      ),
                      Text(
                        'Passo 2 de 2',
                        style: context.textStyles.labelMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Completa o teu perfil',
                    style: context.textStyles.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Escolhe como queres aparecer nos jogos. Podes alterar isto mais tarde.',
                    style: context.textStyles.bodyMedium
                        ?.withColor(BentoColors.textGrey),
                  ),
                  const SizedBox(height: 32),
                  Center(
                    child: ScaleTransition(
                      scale: _fadeScaleAnimation,
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          color: BentoColors.acidLime,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: BentoColors.cardSurface,
                            width: 4,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _selectedAvatar,
                            style: const TextStyle(fontSize: 42),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Wrap(
                      spacing: 12,
                      children: [
                        for (final emoji in avatars)
                          GestureDetector(
                            onTap: () {
                              setState(() => _selectedAvatar = emoji);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: _selectedAvatar == emoji
                                    ? BentoColors.acidLime
                                    : BentoColors.cardSurface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedAvatar == emoji
                                      ? Colors.black
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child:
                                    Text(emoji, style: const TextStyle(fontSize: 26)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  Expanded(
                    child: Form(
                      key: _formKey,
                      child: ListView(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            style: context.textStyles.bodyMedium,
                            decoration: InputDecoration(
                              labelText: 'Nome completo',
                              prefixIcon: const Icon(Icons.person,
                                  color: BentoColors.textGrey),
                              filled: true,
                              fillColor: BentoColors.cardSurface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nome é obrigatório';
                              }
                              if (value.trim().length < 3) {
                                return 'Nome muito curto';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _roleController,
                            style: context.textStyles.bodyMedium,
                            decoration: InputDecoration(
                              labelText: 'Posição em campo',
                              hintText: 'Ex: Avançado, Defesa, Guarda‑redes',
                              hintStyle: context.textStyles.bodySmall,
                              prefixIcon: const Icon(Icons.sports_soccer,
                                  color: BentoColors.textGrey),
                              filled: true,
                              fillColor: BentoColors.cardSurface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Indica a posição que jogas';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : () => _saveProfile(user),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              'Começar a jogar',
                              style: context.textStyles.titleMedium
                                  ?.withColor(Colors.black),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                       onPressed: _isSaving ? null : () => context.go('/explore'),
                      child: Text(
                        'Pular por agora',
                        style: context.textStyles.bodySmall
                            ?.withColor(BentoColors.textGrey),
                      ),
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
}
