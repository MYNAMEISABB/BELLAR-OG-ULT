import 'package:flutter/material.dart';
import 'package:bento_board/theme.dart';
import 'package:bento_board/services/game_service.dart';
import 'package:bento_board/models/game.dart';
import 'package:intl/intl.dart';

class CreateGameModal extends StatefulWidget {
  const CreateGameModal({super.key});

  @override
  State<CreateGameModal> createState() => _CreateGameModalState();
}

class _CreateGameModalState extends State<CreateGameModal> {
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _priceController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _selectedCategory = 'Football';
  String _selectedFormat = '5-a-side';
  bool _isPublic = true;

  final Map<String, List<String>> _formatsByCategory = {
    'Football': ['5-a-side', '7-a-side', '11-a-side'],
    'Basketball': ['3-v-3', '5-v-5'],
    'Padel': ['Doubles', 'Singles'],
  };

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _createGame() {
    if (_titleController.text.isEmpty || _locationController.text.isEmpty) {
      return;
    }

    final dateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final game = Game(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.toUpperCase(),
      category: _selectedCategory.toUpperCase(),
      format: _selectedFormat.toUpperCase(),
      location: _locationController.text,
      dateTime: dateTime,
      price: int.tryParse(_priceController.text) ?? 0,
      isFree: _priceController.text.isEmpty || _priceController.text == '0',
      currentPlayers: 1,
      maxPlayers: 10,
      organizerId: '1',
      organizerName: 'Kadin Calzoni',
      organizerAvatar: '⚽',
      description: 'Join this exciting game!',
      venueImage: 'assets/images/football_player_action_street_soccer_null_1765468482604.jpg',
      isPublic: _isPublic,
      playerIds: ['1'],
    );

    GameService().addGame(game);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: BentoColors.deepCharcoal,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: BentoColors.textGrey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: AppSpacing.horizontalLg,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Host a Game', style: context.textStyles.headlineSmall),
                IconButton(
                  icon: const Icon(Icons.close, color: BentoColors.textGrey),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              padding: AppSpacing.horizontalLg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InputField(
                    label: 'Game Title',
                    controller: _titleController,
                    hint: 'e.g. Sunday League Match',
                  ),
                  const SizedBox(height: 20),
                  _InputField(
                    label: 'Location',
                    controller: _locationController,
                    hint: 'Venue name',
                    prefixIcon: Icons.location_on,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime.now(),
                              lastDate: DateTime.now().add(const Duration(days: 365)),
                            );
                            if (date != null) setState(() => _selectedDate = date);
                          },
                          child: _InputDisplay(
                            label: 'Date',
                            value: DateFormat('EEE, MMM d').format(_selectedDate),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            final time = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime,
                            );
                            if (time != null) setState(() => _selectedTime = time);
                          },
                          child: _InputDisplay(
                            label: 'Time',
                            value: _selectedTime.format(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _InputField(
                          label: 'Price (MZN)',
                          controller: _priceController,
                          hint: '0',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _DropdownField(
                          label: 'Category',
                          value: _selectedCategory,
                          items: _formatsByCategory.keys.toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCategory = value!;
                              _selectedFormat = _formatsByCategory[value]!.first;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _DropdownField(
                    label: 'Session Format',
                    value: _selectedFormat,
                    items: _formatsByCategory[_selectedCategory]!,
                    onChanged: (value) => setState(() => _selectedFormat = value!),
                  ),
                  const SizedBox(height: 20),
                  Text('Session Visibility', style: context.textStyles.labelLarge),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _VisibilityButton(
                          label: 'Public',
                          icon: Icons.public,
                          isSelected: _isPublic,
                          onTap: () => setState(() => _isPublic = true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _VisibilityButton(
                          label: 'Private',
                          icon: Icons.lock,
                          isSelected: !_isPublic,
                          onTap: () => setState(() => _isPublic = false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _createGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: BentoColors.salmon,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      ),
                      child: Text(
                        'Create Game',
                        style: context.textStyles.labelLarge?.withColor(Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;

  const _InputField({
    required this.label,
    required this.controller,
    required this.hint,
    this.prefixIcon,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textStyles.labelLarge),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: context.textStyles.bodyMedium,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: context.textStyles.bodyMedium?.withColor(BentoColors.textGrey),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: BentoColors.textGrey, size: 20) : null,
            filled: true,
            fillColor: BentoColors.cardSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          ),
        ),
      ],
    );
  }
}

class _InputDisplay extends StatelessWidget {
  final String label;
  final String value;

  const _InputDisplay({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textStyles.labelLarge),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: BentoColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(value, style: context.textStyles.bodyMedium),
        ),
      ],
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textStyles.labelLarge),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: BentoColors.cardSurface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButton<String>(
            value: value,
            isExpanded: true,
            underline: const SizedBox(),
            dropdownColor: BentoColors.cardSurface,
            style: context.textStyles.bodyMedium,
            icon: const Icon(Icons.arrow_drop_down, color: BentoColors.textGrey),
            items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _VisibilityButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _VisibilityButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : BentoColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.black : BentoColors.textGrey, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.black : BentoColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
