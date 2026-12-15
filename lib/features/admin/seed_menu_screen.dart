import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/admin_glass.dart';
import '../../services/menu_seed.dart';

/// Admin tool: load a full sample menu in one tap, or relink photos.
class SeedMenuScreen extends StatefulWidget {
  const SeedMenuScreen({super.key});

  @override
  State<SeedMenuScreen> createState() => _SeedMenuScreenState();
}

class _SeedMenuScreenState extends State<SeedMenuScreen> {
  bool _busy = false;

  Future<void> _run(Future<int> Function() job, String doneText) async {
    setState(() => _busy = true);
    try {
      final count = await job();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$doneText ($count items)')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmReplace() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Replace the whole menu?'),
        content: const Text(
          'This deletes ALL current menu items and loads the sample menu. '
              'Categories are added or updated, nothing else is touched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Replace',
              style: TextStyle(color: adminDanger(context)),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _run(MenuSeed.replaceMenu, 'Sample menu loaded');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ink = adminInk(context);
    final muted = adminMuted(context);

    return AdminBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              const AdminHeader(title: 'Load sample menu'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                  children: [
                    // Info
                    AdminCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.orange.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.restaurant_menu_rounded,
                                size: 20, color: AppColors.orange),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              'Fills the app with ${MenuSeed.itemCount} items in 9 categories in one tap. '
                                  'Prices and descriptions are samples, edit them later in Manage Menu.',
                              style: TextStyle(
                                  fontSize: 14, height: 1.45, color: muted),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Warning
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: adminDanger(context).withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              size: 20, color: adminDanger(context)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Loading the full sample menu replaces all current menu items.',
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    AdminButton(
                      label: 'Load full sample menu',
                      isLoading: _busy,
                      onPressed: _busy ? null : _confirmReplace,
                    ),
                    const SizedBox(height: 28),

                    Text(
                      'Uploaded more photos to Cloudinary? Use this to relink all photos '
                          'without touching anything else.',
                      style: TextStyle(fontSize: 13, height: 1.4, color: muted),
                    ),
                    const SizedBox(height: 12),
                    AdminOutlineButton(
                      label: 'Relink photos only',
                      onPressed: _busy
                          ? null
                          : () => _run(
                          MenuSeed.updatePhotosOnly, 'Photos relinked'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}