import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../navigation/auth_aware_navigation.dart';
import '../providers/auth_provider.dart';
import '../utils/app_colors.dart';
import '../widgets/profile_avatar_image.dart';
import '../widgets/web_safe_cropper_dialog.dart';

String _orNotSet(String? value) {
  final v = value?.trim() ?? '';
  return v.isNotEmpty ? v : 'Not set';
}

String _emailLine(AuthProvider auth) {
  final fromDoc = auth.profile?.email.trim() ?? '';
  if (fromDoc.isNotEmpty) return fromDoc;
  final e = auth.user?.email;
  if (e != null && e.trim().isNotEmpty) return e.trim();
  return 'Not set';
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    return ListenableBuilder(
      listenable: auth,
      builder: (context, _) {
        final textTheme = Theme.of(context).textTheme;
        final p = auth.profile;
        debugPrint(
          '[ProfilePhoto][UI] ProfileScreen.build profileNull=${p == null} '
          'photoUrl=${p?.photoUrl}',
        );
        debugPrint(
          '[ProfilePhoto][UI] ProfileScreen ListenableBuilder rebuild '
          'photoUrl=${p?.photoUrl}',
        );

        final displayName = _orNotSet(p?.fullName);
        final email = _emailLine(auth);
        final phone = _orNotSet(p?.phone);
        final address = _orNotSet(p?.address);
        final photoUrl = p?.photoUrl;

        return Scaffold(
          backgroundColor: AppColors.pageBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      authAwareBackIconButton(context, color: AppColors.textPrimary),
                      Expanded(
                        child: Text(
                          'Profile',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _ProfilePhotoHeader(
                    displayName: displayName,
                    email: email,
                    photoUrl: photoUrl,
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'Personal details',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _InfoCard(
                    children: [
                      _InfoRow(
                        icon: Icons.person_outline_rounded,
                        label: 'Full Name',
                        value: displayName,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 36),
                        child: Divider(height: 28, thickness: 1, color: Colors.grey.shade200),
                      ),
                      _InfoRow(
                        icon: Icons.mail_outline_rounded,
                        label: 'Email',
                        value: email,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 36),
                        child: Divider(height: 28, thickness: 1, color: Colors.grey.shade200),
                      ),
                      _InfoRow(
                        icon: Icons.phone_outlined,
                        label: 'Phone Number',
                        value: phone,
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 36),
                        child: Divider(height: 28, thickness: 1, color: Colors.grey.shade200),
                      ),
                      _InfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Address',
                        value: address,
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  Text(
                    'Account',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _ActionTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    subtitle: 'Update your name, phone, and address',
                    onTap: () => _showEditProfileDialog(context),
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    icon: Icons.favorite_outline_rounded,
                    title: 'Wishlist',
                    subtitle: 'Products you have saved',
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.wishlist);
                    },
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order History',
                    subtitle: 'View your past orders',
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.orderHistory);
                    },
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    icon: Icons.logout_rounded,
                    title: 'Logout',
                    subtitle: 'Sign out of your account',
                    iconColor: Colors.red.shade700,
                    titleColor: Colors.red.shade700,
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final err = await context.read<AuthProvider>().signOutUser();
                      if (!context.mounted) return;
                      if (err != null) {
                        messenger.showSnackBar(SnackBar(content: Text(err)));
                        return;
                      }
                      Navigator.pushReplacementNamed(context, AppRoutes.login);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

void _showEditProfileDialog(BuildContext context) {
  final auth = context.read<AuthProvider>();
  final p = auth.profile;
  final email = _emailForEdit(auth);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return _EditProfileDialog(
        messengerContext: context,
        initialFullName: p?.fullName.trim() ?? '',
        initialPhone: p?.phone.trim() ?? '',
        initialAddress: p?.address.trim() ?? '',
        emailReadOnly: email,
      );
    },
  );
}

String _emailForEdit(AuthProvider auth) {
  final fromDoc = auth.profile?.email.trim() ?? '';
  if (fromDoc.isNotEmpty) return fromDoc;
  final e = auth.user?.email?.trim();
  if (e != null && e.isNotEmpty) return e;
  return '';
}

class _ProfilePhotoHeader extends StatefulWidget {
  const _ProfilePhotoHeader({
    required this.displayName,
    required this.email,
    required this.photoUrl,
  });

  final String displayName;
  final String email;
  final String? photoUrl;

  @override
  State<_ProfilePhotoHeader> createState() => _ProfilePhotoHeaderState();
}

class _ProfilePhotoHeaderState extends State<_ProfilePhotoHeader> {
  bool _busy = false;

  CropperSize _webCropperSize() {
    final s = MediaQuery.sizeOf(context);
    const headerFooterChrome = 230.0;
    final maxSide = math.min(s.height - headerFooterChrome, s.width - 64);
    final side = maxSide.floor().clamp(200, 380);
    return CropperSize(width: side, height: side);
  }

  Future<CroppedFile?> _cropPicked(String sourcePath) async {
    debugPrint('[ProfilePhoto][UI] crop start sourcePath=$sourcePath');
    final cropper = ImageCropper();
    final webSize = kIsWeb ? _webCropperSize() : null;
    final ui = [
      AndroidUiSettings(
        toolbarTitle: 'Crop',
        toolbarColor: AppColors.accent,
        toolbarWidgetColor: Colors.white,
        lockAspectRatio: true,
        initAspectRatio: CropAspectRatioPreset.square,
      ),
      IOSUiSettings(
        title: 'Crop',
        aspectRatioLockEnabled: true,
        aspectRatioPickerButtonHidden: true,
      ),
      if (kIsWeb && webSize != null)
        WebUiSettings(
          context: context,
          initialAspectRatio: 1,
          size: webSize,
          customDialogBuilder: (cropperWidget, initCropper, crop, rotate, scale) {
            final w = webSize.width ?? 320;
            final h = webSize.height ?? 320;
            return WebSafeCropperDialog(
              cropper: cropperWidget,
              initCropper: initCropper,
              crop: crop,
              rotate: rotate,
              scale: scale,
              cropperContainerWidth: w.toDouble(),
              cropperContainerHeight: h.toDouble(),
              translations: const WebTranslations.en(),
            );
          },
        ),
    ];
    final result = await cropper.cropImage(
      sourcePath: sourcePath,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 90,
      uiSettings: ui,
    );
    debugPrint(
      '[ProfilePhoto][UI] crop finished cancelled=${result == null} '
      'path=${result?.path}',
    );
    return result;
  }

  Future<void> _pickCropUpload(ImageSource source) async {
    debugPrint('[ProfilePhoto][UI] pick start source=$source');
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    setState(() => _busy = true);
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
      );
      if (picked == null) {
        debugPrint('[ProfilePhoto][UI] pick cancelled (null)');
        return;
      }
      debugPrint('[ProfilePhoto][UI] pick success path=${picked.path}');
      if (!mounted) return;
      final cropped = await _cropPicked(picked.path);
      if (!mounted) return;
      if (cropped == null) {
        debugPrint('[ProfilePhoto][UI] crop cancelled — no upload');
        return;
      }
      final bytes = await cropped.readAsBytes();
      debugPrint('[ProfilePhoto][UI] cropped bytes=${bytes.length}, calling uploadProfilePhoto');
      final err = await auth.uploadProfilePhoto(bytes);
      if (!mounted) return;
      if (err != null) {
        debugPrint('[ProfilePhoto][UI] upload returned error: $err');
        messenger.showSnackBar(SnackBar(content: Text(err)));
      } else {
        debugPrint('[ProfilePhoto][UI] upload flow completed (SnackBar success)');
        messenger.showSnackBar(
          const SnackBar(content: Text('Profile photo updated')),
        );
      }
    } catch (e, st) {
      debugPrint('[ProfilePhoto][UI] pick/crop/upload catch: $e');
      debugPrint('[ProfilePhoto][UI] stack: $st');
      if (mounted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Something went wrong. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removePhoto() async {
    final messenger = ScaffoldMessenger.of(context);
    final auth = context.read<AuthProvider>();
    setState(() => _busy = true);
    try {
      final err = await auth.removeProfilePhoto();
      if (!mounted) return;
      if (err != null) {
        messenger.showSnackBar(SnackBar(content: Text(err)));
      } else {
        messenger.showSnackBar(
          const SnackBar(content: Text('Profile photo removed')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showPhotoSheet(BuildContext sheetContext) {
    final hasPhoto =
        widget.photoUrl != null && widget.photoUrl!.trim().isNotEmpty;
    showModalBottomSheet<void>(
      context: sheetContext,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Selfie'),
              onTap: () async {
                Navigator.pop(ctx);
                await _pickCropUpload(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () async {
                Navigator.pop(ctx);
                await _pickCropUpload(ImageSource.gallery);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline, color: Colors.red.shade700),
                title: Text(
                  'Remove Photo',
                  style: TextStyle(color: Colors.red.shade700),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await _removePhoto();
                },
              ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final photoUrl = widget.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.trim().isNotEmpty;
    debugPrint(
      '[ProfilePhoto][UI] _ProfilePhotoHeader.build photoUrl=$photoUrl hasPhoto=$hasPhoto',
    );
    debugPrint(
      '[ProfilePhoto][UI] _ProfilePhotoHeader reactive rebuild '
      'photoUrl=$photoUrl hasPhoto=$hasPhoto',
    );
    if (hasPhoto) {
      debugPrint(
        '[ProfilePhoto][UI] branch: ProfileAvatarImage url=${photoUrl.trim()}',
      );
    } else {
      debugPrint('[ProfilePhoto][UI] branch: placeholder (no photoUrl)');
    }

    return Column(
      children: [
        SizedBox(
          width: 96,
          height: 96,
          child: Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onTap: _busy ? null : () => _showPhotoSheet(context),
                child: ClipOval(
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: hasPhoto
                        ? ProfileAvatarImage(
                            url: photoUrl.trim(),
                            size: 96,
                            accentColor: AppColors.accent,
                          )
                        : ColoredBox(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            child: Icon(
                              Icons.person_rounded,
                              size: 52,
                              color: AppColors.accent,
                            ),
                          ),
                  ),
                ),
              ),
              if (_busy)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ClipOval(
                      child: ColoredBox(
                        color: Colors.black26,
                        child: Center(
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          widget.displayName,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          widget.email,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({
    required this.messengerContext,
    required this.initialFullName,
    required this.initialPhone,
    required this.initialAddress,
    required this.emailReadOnly,
  });

  final BuildContext messengerContext;
  final String initialFullName;
  final String initialPhone;
  final String initialAddress;
  final String emailReadOnly;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialFullName);
    _phoneController = TextEditingController(text: widget.initialPhone);
    _addressController = TextEditingController(text: widget.initialAddress);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Please enter your full name';
    }
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Please enter a phone number';
    }
    return null;
  }

  String? _validateAddress(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Please enter an address';
    }
    return null;
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(widget.messengerContext);
    setState(() => _saving = true);
    final err = await context.read<AuthProvider>().updateProfile(
          fullName: _nameController.text,
          phone: _phoneController.text,
          address: _addressController.text,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(err)),
      );
      return;
    }
    navigator.pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Profile saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Edit Profile'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Email',
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F5F5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Text(
                  widget.emailReadOnly.isEmpty ? '—' : widget.emailReadOnly,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Full Name',
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                enabled: !_saving,
                validator: _validateName,
                decoration: _decoration('Your name'),
              ),
              const SizedBox(height: 16),
              Text(
                'Phone Number',
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                enabled: !_saving,
                validator: _validatePhone,
                decoration: _decoration('Phone number'),
              ),
              const SizedBox(height: 16),
              Text(
                'Address',
                style: textTheme.labelLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _addressController,
                textInputAction: TextInputAction.done,
                maxLines: 2,
                enabled: !_saving,
                validator: _validateAddress,
                decoration: _decoration('Street, city, etc.'),
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save'),
        ),
      ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 22,
            color: AppColors.accent.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.titleColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final ic = iconColor ?? AppColors.accent;
    final tc = titleColor ?? AppColors.textPrimary;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: ic.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: ic, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: tc,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Colors.grey.shade400,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
