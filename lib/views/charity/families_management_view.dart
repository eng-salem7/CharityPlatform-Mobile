import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../controllers/charity_controller.dart';
import '../../core/constants/app_colors.dart';
import '../widgets/app_image.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/empty_state.dart';

class FamiliesManagementView extends StatefulWidget {
  const FamiliesManagementView({super.key});

  @override
  State<FamiliesManagementView> createState() => _FamiliesManagementViewState();
}

class _FamiliesManagementViewState extends State<FamiliesManagementView> {
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CharityController>().fetchFamilies();
      }
    });
  }

  void _showAddFamilyDialog(BuildContext context) {
    final nameController = TextEditingController();
    final countController = TextEditingController(text: '4');
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    String selectedStatus = 'نشطة - استحقاق عالي';

    String? frontImageBase64;
    String? backImageBase64;
    File? frontImageFile;
    File? backImageFile;

    Future<void> pickImage(bool isFront, ImageSource source, void Function(void Function()) setDialogState) async {
      try {
        final picked = await _picker.pickImage(
          source: source,
          maxWidth: 1000,
          maxHeight: 1000,
          imageQuality: 80,
        );

        if (picked != null) {
          final file = File(picked.path);
          final bytes = await file.readAsBytes();
          final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';

          setDialogState(() {
            if (isFront) {
              frontImageFile = file;
              frontImageBase64 = base64Str;
            } else {
              backImageFile = file;
              backImageBase64 = base64Str;
            }
          });
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('خطأ أثناء اختيار الصورة: $e')),
          );
        }
      }
    }

    void showSourcePicker(bool isFront, void Function(void Function()) setDialogState) {
      showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
        builder: (ctx) => SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.primary),
                title: const Text('اختيار من معرض الصور'),
                onTap: () {
                  Navigator.pop(ctx);
                  pickImage(isFront, ImageSource.gallery, setDialogState);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.secondary),
                title: const Text('التقاط بالكاميرا'),
                onTap: () {
                  Navigator.pop(ctx);
                  pickImage(isFront, ImageSource.camera, setDialogState);
                },
              ),
            ],
          ),
        ),
      );
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.family_restroom, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('إضافة أسرة مستفيدة جديدة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        controller: nameController,
                        label: 'اسم الأسرة أو رب الأسرة *',
                        hint: 'مثال: أسرة أحمد عبد الله',
                        prefixIcon: Icons.person_outline,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: countController,
                              label: 'عدد الأفراد *',
                              hint: '4',
                              keyboardType: TextInputType.number,
                              prefixIcon: Icons.people_outline,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CustomTextField(
                              controller: phoneController,
                              label: 'رقم هاتف الأسرة',
                              hint: '777000000',
                              keyboardType: TextInputType.phone,
                              prefixIcon: Icons.phone_outlined,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: addressController,
                        label: 'موقع وسكن الأسرة',
                        hint: 'مثال: صنعاء - حي الحصبة - جوار المسجد',
                        prefixIcon: Icons.location_on_outlined,
                      ),
                      const SizedBox(height: 12),
                      const Text('درجة الاستحقاق والحالة:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'نشطة - استحقاق عالي', child: Text('نشطة - استحقاق عالي')),
                          DropdownMenuItem(value: 'نشطة - استحقاق متوسط', child: Text('نشطة - استحقاق متوسط')),
                          DropdownMenuItem(value: 'مكتفية مؤقتاً', child: Text('مكتفية مؤقتاً')),
                        ],
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedStatus = val);
                        },
                      ),
                      const SizedBox(height: 16),

                      // ID Card Photos Upload Section
                      const Text(
                        'صورة البطاقة الشخصية لرب الأسرة:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.primary),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          // Front Card Box
                          Expanded(
                            child: _buildIdCardPickerBox(
                              title: 'وجه البطاقة (أمام)',
                              file: frontImageFile,
                              onTap: () => showSourcePicker(true, setDialogState),
                              onRemove: () => setDialogState(() {
                                frontImageFile = null;
                                frontImageBase64 = null;
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Back Card Box
                          Expanded(
                            child: _buildIdCardPickerBox(
                              title: 'ظهر البطاقة (خلف)',
                              file: backImageFile,
                              onTap: () => showSourcePicker(false, setDialogState),
                              onRemove: () => setDialogState(() {
                                backImageFile = null;
                                backImageBase64 = null;
                              }),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  ),
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('يرجى إدخال اسم الأسرة')),
                      );
                      return;
                    }

                    final charityController = context.read<CharityController>();
                    final success = await charityController.addFamily(
                      familyName: nameController.text.trim(),
                      membersCount: int.tryParse(countController.text.trim()) ?? 1,
                      phone: phoneController.text.trim(),
                      address: addressController.text.trim(),
                      idCardFrontImage: frontImageBase64,
                      idCardBackImage: backImageBase64,
                      status: selectedStatus,
                    );

                    if (context.mounted) {
                      Navigator.pop(ctx);
                      if (success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تمت إضافة الأسرة وحفظ بياناتها وصور الهوية بنجاح! 🎉'),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      }
                    }
                  },
                  child: const Text('إضافة الأسرة وحفظها'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildIdCardPickerBox({
    required String title,
    required File? file,
    required VoidCallback onTap,
    required VoidCallback onRemove,
  }) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withAlpha(file != null ? 150 : 60), width: 1.5),
      ),
      child: file != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(file, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: InkWell(
                    onTap: onRemove,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close, color: Colors.white, size: 14),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 4,
                  left: 4,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            )
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 28),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                    textAlign: TextAlign.center,
                  ),
                  const Text('انقر لرفع صورة', style: TextStyle(fontSize: 9, color: Colors.grey)),
                ],
              ),
            ),
    );
  }

  void _showFullScreenImageViewer(BuildContext context, String title, String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
                leading: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
              InteractiveViewer(
                maxScale: 4.0,
                child: AppImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: 380,
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final charityController = context.watch<CharityController>();
    final families = charityController.families;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الأسر المستفيدة'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFamilyDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('إضافة أسرة جديدة'),
        backgroundColor: AppColors.primary,
      ),
      body: charityController.isLoading
          ? const Center(child: CircularProgressIndicator())
          : families.isEmpty
              ? const EmptyState(
                  title: 'لا توجد أسر مسجلة بعد',
                  subtitle: 'قم بإضافة الأسر المستحقة مع أرقامهم ومواقعهم وصور البطاقة لتسهيل وتوثيق توزيع التبرعات',
                  icon: Icons.family_restroom,
                )
              : RefreshIndicator(
                  onRefresh: () => charityController.fetchFamilies(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                    itemCount: families.length,
                    itemBuilder: (context, index) {
                      final family = families[index];
                      final hasFrontImage = family.idCardFrontImage != null && family.idCardFrontImage!.isNotEmpty;
                      final hasBackImage = family.idCardBackImage != null && family.idCardBackImage!.isNotEmpty;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header: Family Name & Status
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary.withAlpha(25),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(Icons.family_restroom, color: AppColors.primary, size: 22),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            family.familyName,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: family.status.contains('عالي')
                                          ? AppColors.error.withAlpha(25)
                                          : AppColors.primary.withAlpha(25),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      family.status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: family.status.contains('عالي') ? AppColors.error : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              const Divider(height: 1),
                              const SizedBox(height: 10),

                              // Info Grid: Members Count & Phone
                              Row(
                                children: [
                                  const Icon(Icons.people_outline, size: 16, color: Colors.grey),
                                  const SizedBox(width: 6),
                                  Text('عدد الأفراد: ${family.membersCount} أشخاص', style: const TextStyle(fontSize: 13)),
                                  if (family.phone != null && family.phone!.isNotEmpty) ...[
                                    const Spacer(),
                                    const Icon(Icons.phone_outlined, size: 16, color: AppColors.secondary),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: () {
                                        Clipboard.setData(ClipboardData(text: family.phone!));
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text('تم نسخ الهاتف: ${family.phone}')),
                                        );
                                      },
                                      child: Text(
                                        family.phone!,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.secondary),
                                      ),
                                    ),
                                  ],
                                ],
                              ),

                              if (family.address != null && family.address!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 16, color: AppColors.primary),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        family.address!,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],

                              const SizedBox(height: 14),

                              // 🪪 ID Cards Visual Section
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.surfaceDarkElevated : const Color(0xFFF8FAFC),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.badge_outlined, size: 16, color: AppColors.primary),
                                        SizedBox(width: 6),
                                        Text(
                                          'صور البطاقة الشخصية لرب الأسرة (انقر للتكبير):',
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        // Front Card View
                                        Expanded(
                                          child: _buildIdCardPreviewTile(
                                            title: 'الوجه الأمامي (أمام)',
                                            imageUrl: family.fullFrontImageUrl,
                                            onTap: hasFrontImage
                                                ? () => _showFullScreenImageViewer(
                                                      context,
                                                      '${family.familyName} - الوجه الأمامي',
                                                      family.fullFrontImageUrl!,
                                                    )
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        // Back Card View
                                        Expanded(
                                          child: _buildIdCardPreviewTile(
                                            title: 'الوجه الخلفي (خلف)',
                                            imageUrl: family.fullBackImageUrl,
                                            onTap: hasBackImage
                                                ? () => _showFullScreenImageViewer(
                                                      context,
                                                      '${family.familyName} - الوجه الخلفي',
                                                      family.fullBackImageUrl!,
                                                    )
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Bottom Row: Delete
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton.icon(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 18),
                                    label: const Text('حذف الأسرة', style: TextStyle(color: AppColors.error, fontSize: 12)),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('حذف الأسرة'),
                                          content: Text('هل أنت متأكد من رغبتك في حذف أسرة "${family.familyName}"؟'),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('إلغاء')),
                                            TextButton(
                                              onPressed: () => Navigator.pop(ctx, true),
                                              child: const Text('حذف', style: TextStyle(color: AppColors.error)),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        charityController.deleteFamily(family.id);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('تم حذف الأسرة من السجل')),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildIdCardPreviewTile({
    required String title,
    required String? imageUrl,
    required VoidCallback? onTap,
  }) {
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasImage ? AppColors.primary.withAlpha(120) : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        child: hasImage
            ? Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: AppImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.vertical(bottom: Radius.circular(8)),
                      ),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const Positioned(
                    top: 4,
                    left: 4,
                    child: CircleAvatar(
                      radius: 10,
                      backgroundColor: Colors.black54,
                      child: Icon(Icons.fullscreen, color: Colors.white, size: 14),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.image_not_supported_outlined, size: 24, color: Colors.grey),
                  const SizedBox(height: 4),
                  Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  const Text('(غير متوفرة)', style: TextStyle(fontSize: 9, color: Colors.grey)),
                ],
              ),
      ),
    );
  }
}
