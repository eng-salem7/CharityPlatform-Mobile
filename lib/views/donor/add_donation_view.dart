import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/donation_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/app_image.dart';

class AddDonationView extends StatefulWidget {
  const AddDonationView({super.key});

  @override
  State<AddDonationView> createState() => _AddDonationViewState();
}

class _AddDonationViewState extends State<AddDonationView> {
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _locationController = TextEditingController(text: 'الرياض - حي النرجس');
  final ImagePicker _picker = ImagePicker();

  DateTime? _expiryDate;
  DateTime? _pickupTime;
  String _selectedCategory = 'غذاء';
  String _selectedImage = 'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=800&auto=format&fit=crop&q=80';
  bool _isCustomPickedImage = false;

  final List<Map<String, dynamic>> _categories = [
    {
      'id': 'غذاء',
      'name': 'غذاء / وجبات طعام',
      'icon': Icons.restaurant,
      'emoji': '🍲',
      'namePlaceholder': 'مثال: سلة خضار طازجة، 10 وجبات أرز مع دجاج',
      'descPlaceholder': 'يرجى كتابة حالة المواد، تاريخ طهيها إن كان طعاماً مطبوخاً، أو أي تفاصيل أخرى تهم المستفيد...',
      'defaultImage': 'https://images.unsplash.com/photo-1593113598332-cd288d649433?w=800&auto=format&fit=crop&q=80',
    },
    {
      'id': 'دواء',
      'name': 'دواء ومستلزمات طبية',
      'icon': Icons.medication_outlined,
      'emoji': '💊',
      'namePlaceholder': 'مثال: دواء ضغط، أنسولين، مسكنات، أجهزة قياس سكر',
      'descPlaceholder': 'يرجى كتابة الاسم العلمي للدواء، تاريخ الانتهاء، وظروف الحفظ...',
      'defaultImage': 'https://images.unsplash.com/photo-1584308666744-24d5c474f2ae?w=800&auto=format&fit=crop&q=80',
    },
    {
      'id': 'ملابس',
      'name': 'ملابس وكسوة',
      'icon': Icons.checkroom_outlined,
      'emoji': '👕',
      'namePlaceholder': 'مثال: ملابس شتوية أطفال، كسوة عيد رجالي مقاس L',
      'descPlaceholder': 'يرجى كتابة حالة الملابس (جديدة / مستعملة بحالة ممتازة)، والمقاسات والفئة...',
      'defaultImage': 'https://images.unsplash.com/photo-1512436991641-6745cdb1723f?w=800&auto=format&fit=crop&q=80',
    },
    {
      'id': 'أجهزة وأثاث',
      'name': 'أجهزة وأثاث منزلي',
      'icon': Icons.chair_outlined,
      'emoji': '🛋️',
      'namePlaceholder': 'مثال: ثلاجة صغيرة، غسالة ملابس، كرسي متحرك',
      'descPlaceholder': 'يرجى كتابة حالة الجهاز ونظافته ومدى جاهزيته للاستخدام المباشر...',
      'defaultImage': 'https://images.unsplash.com/photo-1584269600464-37b1b58a9fe7?w=800&auto=format&fit=crop&q=80',
    },
    {
      'id': 'غير ذلك',
      'name': 'غير ذلك',
      'icon': Icons.inventory_2_outlined,
      'emoji': '📦',
      'namePlaceholder': 'اكتب اسم المادة أو الشيء المتبرع به هنا...',
      'descPlaceholder': 'اكتب وصفاً شاملاً وتفاصيل المادة...',
      'defaultImage': 'https://images.unsplash.com/photo-1532629345422-7515f3d16bb6?w=800&auto=format&fit=crop&q=80',
    },
  ];

  Map<String, dynamic> get _currentCategoryConfig {
    return _categories.firstWhere(
      (c) => c['id'] == _selectedCategory,
      orElse: () => _categories.first,
    );
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _onCategoryChanged(String? newCategory) {
    if (newCategory != null && newCategory != _selectedCategory) {
      setState(() {
        _selectedCategory = newCategory;
        if (!_isCustomPickedImage) {
          _selectedImage = _currentCategoryConfig['defaultImage'];
        }
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';

        setState(() {
          _selectedImage = base64String;
          _isCustomPickedImage = true;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم اختيار الصورة بنجاح!'),
              backgroundColor: AppColors.success,
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تعذر تحميل الصورة: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'اختيار صورة التبرع',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.primaryLight,
                    child: Icon(Icons.camera_alt, color: Colors.white),
                  ),
                  title: const Text('التقاط صورة من الكاميرا'),
                  subtitle: const Text('تصوير المادة أو التبرع مباشرة'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.secondary,
                    child: Icon(Icons.photo_library, color: Colors.white),
                  ),
                  title: const Text('اختيار من المعرض (Gallery)'),
                  subtitle: const Text('اختيار صورة محفوظة في الهاتف'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_isCustomPickedImage) ...[
                  const Divider(),
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Colors.grey,
                      child: Icon(Icons.refresh, color: Colors.white),
                    ),
                    title: const Text('استعادة الصورة الافتراضية للصنف'),
                    onTap: () {
                      Navigator.pop(ctx);
                      setState(() {
                        _selectedImage = _currentCategoryConfig['defaultImage'];
                        _isCustomPickedImage = false;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _onPickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  void _onPickPickupTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (pickedTime != null) {
        setState(() {
          _pickupTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  void _showSuccessGuidanceDialog(String productName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success.withAlpha(30),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: 54,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'تم نشر تبرعك بنجاح!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'جزاك الله خيراً وجعلها في ميزان حسناتك',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(ctx).textTheme.bodyMedium?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withAlpha(40)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                        SizedBox(width: 8),
                        Text(
                          'ماذا سيحدث بعد ذلك؟',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildGuidanceStep(
                      '1',
                      'الظهور للمحتاجين:',
                      'تبرعك أصبح متاحاً الآن لكافة المستفيدين والجمعيات المسجلة في المنصة.',
                    ),
                    const SizedBox(height: 8),
                    _buildGuidanceStep(
                      '2',
                      'استقبال الطلبات:',
                      'عندما يطلب أحد المستفيدين تبرعك، سيظهر طلبه في شاشة «طلبات التبرعات».',
                    ),
                    const SizedBox(height: 8),
                    _buildGuidanceStep(
                      '3',
                      'الموافقة والتنسيق:',
                      'يمكنك مراجعة تفاصيل الطلب والموافقة عليه والتواصل معه هاتفياً لتسليم التبرع.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'فهمت، العودة للرئيسية',
                icon: Icons.check,
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGuidanceStep(String number, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12, color: Colors.black87, height: 1.4),
              children: [
                TextSpan(
                  text: '$title ',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                TextSpan(
                  text: desc,
                  style: const TextStyle(color: AppColors.textSecondaryLight),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _onSubmit() async {
    if (_formKey.currentState!.validate()) {
      final auth = context.read<AuthController>();
      final donationController = context.read<DonationController>();
      final user = auth.currentUser;

      if (user != null) {
        final productName = _productNameController.text.trim();
        final success = await donationController.createDonation(
          productName: productName,
          description: _descriptionController.text.trim(),
          quantity: int.tryParse(_quantityController.text.trim()) ?? 1,
          expiryDate: _expiryDate,
          pickupLocation: _locationController.text.trim(),
          pickupTime: _pickupTime,
          donorId: user.id,
          donorName: user.fullName,
          imageUrl: _selectedImage,
        );

        if (success && mounted) {
          _showSuccessGuidanceDialog(productName);
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(donationController.errorMessage ?? 'تعذر إضافة التبرع'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final donationController = context.watch<DonationController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final catConfig = _currentCategoryConfig;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة تبرع جديد'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Category Dropdown (كما في الـ MVC)
              Text(
                'صنف التبرع / الفائض *',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDarkElevated : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.white24 : AppColors.borderLight,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary),
                    dropdownColor: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    items: _categories.map((cat) {
                      return DropdownMenuItem<String>(
                        value: cat['id'] as String,
                        child: Row(
                          children: [
                            Text(
                              cat['emoji'] as String,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                cat['name'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: _onCategoryChanged,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. Product Name with Dynamic Placeholder
              CustomTextField(
                controller: _productNameController,
                label: 'اسم المنتج / التبرع *',
                hint: catConfig['namePlaceholder'] as String,
                prefixIcon: catConfig['icon'] as IconData,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'يرجى إدخال اسم التبرع';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 3. Description with Dynamic Hint
              CustomTextField(
                controller: _descriptionController,
                label: 'الوصف وتفاصيل التبرع',
                hint: catConfig['descPlaceholder'] as String,
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // 4. Quantity
              CustomTextField(
                controller: _quantityController,
                label: 'الكمية *',
                hint: '1',
                prefixIcon: Icons.format_list_numbered,
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'يرجى إدخال الكمية';
                  final qty = int.tryParse(val);
                  if (qty == null || qty < 1) return 'الكمية يجب أن تكون 1 على الأقل';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // 5. Expiry Date & Pickup Time
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('تاريخ انتهاء الصلاحية', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: _onPickExpiryDate,
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(
                            _expiryDate != null ? DateFormatter.formatShort(_expiryDate) : 'حدد التاريخ',
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('وقت الاستلام (اختياري)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          onPressed: _onPickPickupTime,
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(
                            _pickupTime != null ? DateFormatter.formatShort(_pickupTime) : 'حدد الوقت',
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 6. Location
              CustomTextField(
                controller: _locationController,
                label: 'موقع الاستلام *',
                hint: 'الرياض - حي الروضة',
                prefixIcon: Icons.location_on_outlined,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'يرجى إدخال موقع الاستلام';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // 7. Image Upload & Selection Options
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'صورة التبرع:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  TextButton.icon(
                    onPressed: _showImagePickerModal,
                    icon: const Icon(Icons.add_a_photo, size: 18),
                    label: const Text('رفع / تصوير صورة', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Selected Image Preview Banner
              Container(
                height: 140,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AppImage(
                        imageUrl: _selectedImage,
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(160),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isCustomPickedImage ? Icons.camera_alt : Icons.image,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isCustomPickedImage ? 'صورة مرفوعة من الهاتف' : 'صورة افتراضية للصنف',
                                style: const TextStyle(color: Colors.white, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: IconButton.filled(
                          onPressed: _showImagePickerModal,
                          icon: const Icon(Icons.edit, size: 16),
                          style: IconButton.styleFrom(backgroundColor: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Preset Suggestions
              const Text(
                'أو اختر من الصور المقترحة:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondaryLight),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final item = _categories[index];
                    final isSelected = !_isCustomPickedImage && _selectedImage == item['defaultImage'];
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedImage = item['defaultImage'] as String;
                        _isCustomPickedImage = false;
                      }),
                      child: Container(
                        width: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.network(item['defaultImage'] as String, fit: BoxFit.cover),
                              Container(
                                color: Colors.black.withAlpha(80),
                                alignment: Alignment.bottomCenter,
                                padding: const EdgeInsets.all(4),
                                child: Text(
                                  item['name'] as String,
                                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isSelected)
                                const Center(
                                  child: Icon(Icons.check_circle, color: AppColors.primaryLight, size: 24),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),

              // 8. Submit Button
              CustomButton(
                text: 'نشر التبرع الآن',
                icon: Icons.check,
                onPressed: _onSubmit,
                isLoading: donationController.isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
