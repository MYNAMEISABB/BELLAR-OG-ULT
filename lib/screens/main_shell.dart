import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:bento_board/theme.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  final int currentIndex;

  const MainShell({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 24, right: 24, bottom: 24),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: BentoColors.cardSurface,
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _NavItem(
                icon: Icons.explore_outlined,
                isSelected: widget.currentIndex == 0,
                onTap: () => context.go('/explore'),
              ),
              _NavItem(
                icon: Icons.stadium_outlined,
                isSelected: widget.currentIndex == 1,
                onTap: () => context.go('/fields'),
              ),
              _NavItem(
                icon: Icons.navigation_outlined,
                isSelected: widget.currentIndex == 2,
                onTap: () => context.go('/nearby'),
              ),
              _NavItem(
                icon: Icons.person_outline,
                isSelected: widget.currentIndex == 3,
                onTap: () => context.go('/profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? BentoColors.acidLime : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.black : BentoColors.textGrey,
          size: 26,
        ),
      ),
    );
  }
}
