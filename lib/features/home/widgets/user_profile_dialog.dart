import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/sound_engine.dart';
import '../../../core/services/user_profile_service.dart';
import '../../../shared/widgets/bouncy_card.dart';

class UserProfileDialog extends StatefulWidget {
  const UserProfileDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const UserProfileDialog(),
    );
  }

  @override
  State<UserProfileDialog> createState() => _UserProfileDialogState();
}

class _UserProfileDialogState extends State<UserProfileDialog> {
  final TextEditingController _nameController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String _selectedPhoto = '';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final profile = UserProfileService();
    _nameController.text = profile.name;
    _selectedPhoto = profile.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    SoundEngine().playClick();
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 85,
      );
      if (file != null) {
        setState(() {
          _selectedPhoto = file.path;
          _errorMessage = null;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  void _showImageSourceSheet() {
    SoundEngine().playClick();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Pilih Sumber Foto',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: AppColors.daylightSky,
                ),
                title: const Text(
                  'Buka Galeri Foto',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.storybookTeal,
                ),
                title: const Text(
                  'Gunakan Kamera',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorMessage = 'Yuk, tuliskan namamu dulu ya!');
      SoundEngine().playPop();
      return;
    }
    if (_selectedPhoto.isEmpty) {
      setState(
        () => _errorMessage = 'Pilih foto atau salah satu karakter di bawah ya!',
      );
      SoundEngine().playPop();
      return;
    }

    SoundEngine().playWinStar();
    await UserProfileService().saveProfile(
      name: name,
      photoPath: _selectedPhoto,
    );

    if (mounted) {
      Navigator.pop(context);
      SoundEngine().speakWord('Halo, $name! Selamat bermain!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: AppColors.honeyBorder, width: 2),
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Halo Teman Ceria!',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Isi nama panggilan dan pilih karakter favoritmu.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMedium,
                ),
              ),
              const SizedBox(height: 18),

              // Avatar Preview with Camera Badge
              Semantics(
                button: true,
                label: 'Unggah foto profil',
                child: GestureDetector(
                  onTap: _showImageSourceSheet,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: AppColors.honeySoft,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.honeyBorder,
                            width: 3,
                          ),
                        ),
                        child: ClipOval(
                          child: _buildAvatarPreview(),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: const BoxDecoration(
                          color: AppColors.storybookTeal,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  foregroundColor: AppColors.daylightSky,
                ),
                onPressed: _showImageSourceSheet,
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: const Text(
                  'Unggah dari HP / Kamera',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),

              const SizedBox(height: 6),
              const Text(
                'Atau pilih karakter:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 10),

              // Preset Avatars Selector (52x52dp toddler-safe targets)
              SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: UserProfileService.presetAvatars.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = UserProfileService.presetAvatars[index];
                    final isSelected = _selectedPhoto == item['id'];
                    final assetPath = item['asset'];

                    return Semantics(
                      button: true,
                      selected: isSelected,
                      label: 'Karakter ${item['label']}',
                      child: BouncyCard(
                        onTap: () {
                          SoundEngine().playClick();
                          setState(() {
                            _selectedPhoto = item['id']!;
                            _errorMessage = null;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.honeySoft
                                : AppColors.surfaceSand,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.honeyStrong
                                  : AppColors.borderWarm,
                              width: isSelected ? 2.5 : 1.5,
                            ),
                          ),
                          child: Center(
                            child: assetPath != null
                                ? Image.asset(
                                    assetPath,
                                    width: 34,
                                    height: 34,
                                    fit: BoxFit.contain,
                                  )
                                : Text(
                                    item['emoji']!,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 18),

              // Name Input
              TextField(
                controller: _nameController,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: 'Tulis nama panggilanmu...',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textMedium,
                    fontWeight: FontWeight.w500,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  filled: true,
                  fillColor: AppColors.canvasCream,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: AppColors.borderWarm,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: AppColors.borderWarm,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: AppColors.storybookTeal,
                      width: 2,
                    ),
                  ),
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.rubyRed,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],

              const SizedBox(height: 20),

              // Action Buttons (>= 48dp height, WCAG AA verified)
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textMedium,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Nanti Saja',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.honeyAccent,
                          foregroundColor: AppColors.cocoaInk,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: _save,
                        child: const Text(
                          'Simpan',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarPreview() {
    if (UserProfileService.isLocalFile(_selectedPhoto)) {
      return Image.file(
        File(_selectedPhoto),
        fit: BoxFit.cover,
        width: 92,
        height: 92,
      );
    }

    final presetAsset = UserProfileService.getPresetAssetPath(_selectedPhoto);
    if (presetAsset != null) {
      return Center(
        child: Image.asset(
          presetAsset,
          width: 62,
          height: 62,
          fit: BoxFit.contain,
        ),
      );
    }

    final emoji = UserProfileService.getPresetEmoji(_selectedPhoto);
    if (emoji != null) {
      return Center(
        child: Text(emoji, style: const TextStyle(fontSize: 48)),
      );
    }

    return Center(
      child: SvgPicture.asset(
        'assets/icons/app_icon.svg',
        width: 92,
        height: 92,
        fit: BoxFit.cover,
      ),
    );
  }
}
