import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class ProfileTab extends StatefulWidget {
  final User user;

  const ProfileTab({super.key, required this.user});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final ImagePicker _picker = ImagePicker();
  bool _isUpdatingPhoto = false;
  String? _photoDataUrl;

  static const _accentBlue = Color(0xFF3B66F5);
  static const _promoYellow = Color(0xFFFFD200);

  @override
  void initState() {
    super.initState();
    _photoDataUrl = widget.user.photoURL;
  }

  Future<void> _pickProfileImage() async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );
      if (picked == null) return;

      setState(() => _isUpdatingPhoto = true);

      final bytes = await picked.readAsBytes();
      final mime = picked.mimeType ?? 'image/jpeg';
      final dataUrl = 'data:$mime;base64,${base64Encode(bytes)}';

      setState(() => _photoDataUrl = dataUrl);

      // ព្យាយាមរក្សា photoURL លើ Firebase Auth (បើវែងពេកលើស 2048 តួអក្សរ នឹងនៅបង្ហាញក្នុង session នេះ)
      if (dataUrl.length <= 2048) {
        await widget.user.updatePhotoURL(dataUrl);
        await widget.user.reload();
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('បានផ្លាស់ប្តូររូបភាព Profile រួចរាល់')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('មិនអាចជ្រើសរើសរូបភាពបានទេ: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdatingPhoto = false);
      }
    }
  }

  Future<void> _setImageUrlDialog() async {
    final controller = TextEditingController(
      text: (_photoDataUrl != null && !_photoDataUrl!.startsWith('data:'))
          ? _photoDataUrl
          : '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ដាក់ Link រូបភាព (URL)'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'https://example.com/avatar.jpg',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('រក្សាទុក'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final url = controller.text.trim();
    if (url.isEmpty) return;

    setState(() => _isUpdatingPhoto = true);
    try {
      await widget.user.updatePhotoURL(url);
      await widget.user.reload();
      setState(() => _photoDataUrl = url);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('បានរក្សាទុករូបភាព Profile')),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingPhoto = false);
    }
  }

  Future<void> _editNameDialog() async {
    final controller = TextEditingController(
      text: widget.user.displayName ?? '',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('កែឈ្មោះគណនី'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'ឈ្មោះពេញ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('បោះបង់'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('រក្សាទុក'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    final newName = controller.text.trim();
    if (newName.isEmpty) return;

    await widget.user.updateDisplayName(newName);
    await widget.user.reload();
    if (mounted) setState(() {});
  }

  ImageProvider? _buildAvatarImage() {
    final src = _photoDataUrl ?? widget.user.photoURL;
    if (src == null || src.isEmpty) return null;
    if (src.startsWith('data:')) {
      final commaIdx = src.indexOf(',');
      if (commaIdx != -1) {
        final bytes = base64Decode(src.substring(commaIdx + 1));
        return MemoryImage(bytes);
      }
    }
    return NetworkImage(src);
  }

  @override
  Widget build(BuildContext context) {
    final displayName =
        (widget.user.displayName != null && widget.user.displayName!.isNotEmpty)
            ? widget.user.displayName!
            : 'User Account';
    final avatarImage = _buildAvatarImage();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      children: [
        // Header Card
        Container(
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: _accentBlue,
                    backgroundImage: avatarImage,
                    child: _isUpdatingPhoto
                        ? const CircularProgressIndicator(color: Colors.white)
                        : (avatarImage == null
                            ? const Icon(
                                Icons.person_rounded,
                                size: 54,
                                color: Colors.white,
                              )
                            : null),
                  ),
                  GestureDetector(
                    onTap: _isUpdatingPhoto ? null : _pickProfileImage,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _promoYellow,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        size: 18,
                        color: Color(0xFF141414),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                displayName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.user.email ?? '',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _pickProfileImage,
                    icon: const Icon(Icons.photo_library_outlined, size: 17),
                    label: const Text('ជ្រើសរូបភាព'),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _setImageUrlDialog,
                    icon: const Icon(Icons.link, size: 17),
                    label: const Text('ដាក់ URL'),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Account Settings List
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined, color: _accentBlue),
                title: const Text('កែឈ្មោះគណនី (Display Name)'),
                subtitle: Text(displayName),
                trailing: const Icon(Icons.chevron_right),
                onTap: _editNameDialog,
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.verified_user_outlined, color: _accentBlue),
                title: const Text('ស្ថានភាពគណនី'),
                subtitle: const Text('Firebase Authentication Active'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Logout Button
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5252),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              elevation: 2,
            ),
          ),
        ),
      ],
    );
  }
}