import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_data.dart';
import '../../../core/services/sound_engine.dart';
import '../../../shared/widgets/edu_stage_widgets.dart';
import '../../../shared/widgets/responsive_stage_layout.dart';

class VehiclesScreen extends StatefulWidget {
  final VoidCallback onBack;
  const VehiclesScreen({super.key, required this.onBack});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  late EduItem selectedVehicle;

  @override
  void initState() {
    super.initState();
    selectedVehicle = AppData.vehicles.first;
  }

  void _playVehicleSound(EduItem vehicle) {
    SoundEngine().playAsset(vehicle.soundAsset);
  }

  void _spellVehicle(EduItem vehicle) {
    SoundEngine().spellSyllables(vehicle.syllables, vehicle.name);
  }

  void _selectVehicle(EduItem vehicle) {
    setState(() => selectedVehicle = vehicle);
    _playVehicleSound(vehicle);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted && selectedVehicle.id == vehicle.id) {
        _spellVehicle(vehicle);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveStageLayout(
      title: 'Kendaraan',
      subtitle: 'Sentuh kendaraan untuk klakson & ejaannya',
      onBack: widget.onBack,
      stageCard: EduStageCard(
        item: selectedVehicle,
        assetCategory: 'vehicles',
        accentColor: AppColors.daylightSky,
        softTintColor: AppColors.daylightSkySoft,
        soundButtonLabel: 'Bunyi Mesin',
        onTapArtwork: () => _selectVehicle(selectedVehicle),
        onPlaySound: () => _playVehicleSound(selectedVehicle),
        onSpell: () => _spellVehicle(selectedVehicle),
      ),
      gridView: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount =
              ResponsiveStageLayout.gridColumnsForWidth(constraints.maxWidth);

          return GridView.builder(
            padding: const EdgeInsets.only(bottom: 24),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.15,
            ),
            itemCount: AppData.vehicles.length,
            itemBuilder: (context, index) {
              final vehicle = AppData.vehicles[index];
              return EduGridTile(
                item: vehicle,
                assetCategory: 'vehicles',
                isSelected: vehicle.id == selectedVehicle.id,
                accentColor: AppColors.daylightSky,
                softTintColor: AppColors.daylightSkySoft,
                onTap: () => _selectVehicle(vehicle),
              );
            },
          );
        },
      ),
    );
  }
}
