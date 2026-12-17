import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/user_profile_service.dart';
import '../../features/home/widgets/user_profile_dialog.dart';
import '../../features/parental_gate/widgets/parental_gate_dialog.dart';
import 'bouncy_card.dart';

class TopKioskBar extends StatelessWidget {
  const TopKioskBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: const BoxDecoration(
        color: AppColors.canvasCream,
        border: Border(
          bottom: BorderSide(color: AppColors.borderWarm, width: 1.5),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: UserProfileService(),
          builder: (context, _) {
            final profile = UserProfileService();
            return Row(
              children: [
                // Avatar with toddler-safe 48dp tap target to edit profile
                Semantics(
                  button: true,
                  label: 'Ubah profil ${profile.displayName}',
                  child: BouncyCard(
                    onTap: () => UserProfileDialog.show(context),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.honeySoft,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.honeyBorder,
                          width: 2.5,
                        ),
                      ),
                      child: ClipOval(
                        child: _buildAvatar(profile.photoPath),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Dunia Anak Ceria',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.storybookTeal,
                        ),
                      ),
                      Text(
                        'Halo, ${profile.displayName}!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          height: 1.15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Buka pengaturan orang tua',
                  child: BouncyCard(
                    onTap: () => ParentalGateDialog.show(context),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.honeySoft,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.honeyBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SvgPicture.asset(
                            'assets/icons/ui/ic_shield.svg',
                            width: 18,
                            height: 18,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Orang Tua',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.honeyInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatar(String photoPath) {
    if (UserProfileService.isLocalFile(photoPath)) {
      return Image.file(
        File(photoPath),
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      );
    }

    final presetAsset = UserProfileService.getPresetAssetPath(photoPath);
    if (presetAsset != null) {
      return Padding(
        padding: const EdgeInsets.all(5),
        child: Image.asset(
          presetAsset,
          width: 38,
          height: 38,
          fit: BoxFit.contain,
        ),
      );
    }

    final emoji = UserProfileService.getPresetEmoji(photoPath);
    if (emoji != null) {
      return Center(
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      );
    }

    return SvgPicture.asset(
      'assets/icons/app_icon.svg',
      width: 48,
      height: 48,
      fit: BoxFit.cover,
    );
  }
}
