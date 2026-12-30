import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_navigator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_text.dart';
import '../../core/utils/arabic_format.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/screen_layout.dart';
import '../../core/widgets/surfaces.dart';
import '../../data/sample_data.dart';
import '../../domain/entities/listing.dart';
import '../listing/listings_view_model.dart';
import 'my_listings_screen.dart';

typedef _FieldSpec = ({String label, String hint});

/// Labels and hints that change with the listing type.
class _FormSpec {
  const _FormSpec({
    required this.image,
    required this.unit,
    required this.category,
    required this.title,
    required this.place,
    required this.price,
    required this.first,
    required this.firstKind,
    required this.second,
    required this.secondKind,
    required this.description,
  });

  final String image;
  final PriceUnit unit;
  final String category;
  final String title;
  final String place;
  final _FieldSpec price;
  final _FieldSpec first;
  final FactKind firstKind;
  final _FieldSpec second;
  final FactKind secondKind;
  final String description;

  static _FormSpec of(ListingType type) => switch (type) {
    ListingType.service => const _FormSpec(
      image: AppImages.printing,
      unit: PriceUnit.perPage,
      category: 'خدمات',
      title: 'طباعة مستندات',
      place: 'مكتبة قَلَم، الرمال، غزة',
      price: (label: 'السعر للصفحة', hint: '٢'),
      first: (label: 'متطلبات الطلب', hint: 'ملف وتعليمات الطباعة'),
      firstKind: FactKind.contents,
      second: (label: 'الدوام', hint: 'حتى ٩ مساءً'),
      secondKind: FactKind.hours,
      description: 'طباعة ملوّنة على ورق A4، وجه واحد.\nالاستلام من المكتبة.',
    ),
    ListingType.sale => const _FormSpec(
      image: AppImages.drill,
      unit: PriceUnit.total,
      category: 'بيع وشراء',
      title: 'دريل جديد',
      place: 'النصر، غزة',
      price: (label: 'سعر البيع', hint: '١٨٠'),
      first: (label: 'حالة المنتج', hint: 'جديد'),
      firstKind: FactKind.condition,
      second: (label: 'طريقة التسعير', hint: 'سعر ثابت'),
      secondKind: FactKind.contents,
      description: 'دريل كهربائي جديد مع بطارية وشاحن.\nالفحص والاستلام في النصر.',
    ),
    ListingType.rental => const _FormSpec(
      image: AppImages.hall,
      unit: PriceUnit.perDay,
      category: 'إيجار',
      title: 'صالة الياسمين للأفراح',
      place: 'تل الهوا، غزة',
      price: (label: 'السعر لليوم', hint: '٨٠٠'),
      first: (label: 'السعة', hint: 'حتى ٣٠٠ ضيف'),
      firstKind: FactKind.capacity,
      second: (label: 'الفترة', hint: 'من ٥ إلى ٩ مساءً'),
      secondKind: FactKind.hours,
      description: 'صالة مناسبات مع الطاولات والكراسي.\nتأكيد الحجز بعد قبول العرض.',
    ),
  };
}

class ListingFormScreen extends StatefulWidget {
  const ListingFormScreen({super.key, required this.type});

  final ListingType type;

  @override
  State<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends State<ListingFormScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _place = TextEditingController();
  final _price = TextEditingController();
  final _first = TextEditingController();
  final _second = TextEditingController();
  final _description = TextEditingController();
  late final _spec = _FormSpec.of(widget.type);
  late String _image = _spec.image;
  bool _isPublishing = false;

  @override
  void dispose() {
    for (final controller in [_title, _place, _price, _first, _second, _description]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Connect the `image_picker` package here to use the phone's gallery.
  Future<void> _chooseImage() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final image in AppImages.all)
                InkWell(
                  onTap: () => Navigator.of(context).pop(image),
                  child: AppImage(image, width: 100, height: 84),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) setState(() => _image = picked);
  }

  Future<void> _publish() async {
    if (_isPublishing || !_form.currentState!.validate()) return;
    setState(() => _isPublishing = true);

    final place = _place.text.trim();
    final listing = Listing(
      id: 'user-${DateTime.now().microsecondsSinceEpoch}',
      type: widget.type,
      title: _title.text.trim(),
      price: ArabicFormat.parseNumber(_price.text)!,
      unit: _spec.unit,
      image: _image,
      area: place.split('،').first.trim(),
      cardPlace: place,
      category: _spec.category,
      description: _description.text.trim(),
      facts: [
        ListingFact(FactKind.place, place),
        ListingFact(_spec.firstKind, _first.text.trim()),
        ListingFact(_spec.secondKind, _second.text.trim()),
      ],
      isMine: true,
    );
    final published = await context.read<ListingsViewModel>().publish(listing);
    if (!mounted) return;
    setState(() => _isPublishing = false);
    if (published) {
      AppNavigator.pushFromRoot(context, const MyListingsScreen());
    } else {
      showMessage(context, actionFailedMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: ScreenLayout(
        title: 'تفاصيل الإعلان',
        footer: [
          PrimaryButton(
            'نشر الإعلان',
            icon: AppIcons.circleCheck,
            isLoading: _isPublishing,
            onPressed: _publish,
          ),
          const FooterHint('النشر مجانًا عند الإطلاق'),
        ],
        children: [
          InkWell(
            onTap: _chooseImage,
            borderRadius: BorderRadius.circular(14),
            child: Row(
              children: [
                AppImage(_image, width: 124, height: 104, radius: 14),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusPill(widget.type.singular, minWidth: 100),
                      const SizedBox(height: 8),
                      Text('الصورة الرئيسية', style: AppText.label),
                      Text('تظهر بأول بطاقة الإعلان. اضغط لتغييرها.', style: AppText.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _LabeledField(label: 'عنوان الإعلان', hint: _spec.title, controller: _title),
          _pair(
            _LabeledField(label: 'الموقع', hint: _spec.place, controller: _place),
            _LabeledField(
              label: _spec.price.label,
              hint: _spec.price.hint,
              controller: _price,
              isPrice: true,
            ),
          ),
          _pair(
            _LabeledField(label: _spec.first.label, hint: _spec.first.hint, controller: _first),
            _LabeledField(label: _spec.second.label, hint: _spec.second.hint, controller: _second),
          ),
          _LabeledField(
            label: 'الوصف',
            hint: _spec.description,
            controller: _description,
            lines: 3,
          ),
          Row(
            children: [
              const Icon(AppIcons.shieldCheck, size: 18, color: AppColors.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'رقمك مخفي والتواصل داخل وفّرها.',
                  style: AppText.small.copyWith(color: AppColors.success),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pair(Widget wide, Widget narrow) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: 11, child: wide),
      const SizedBox(width: 12),
      Expanded(flex: 9, child: narrow),
    ],
  );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.hint,
    required this.controller,
    this.isPrice = false,
    this.lines = 1,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final bool isPrice;
  final int lines;

  String? _validate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'هالخانة مطلوبة';
    if (isPrice && (ArabicFormat.parseNumber(text) ?? 0) <= 0) return 'اكتب سعرًا صحيحًا';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: AppText.smallBold),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            validator: _validate,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            minLines: lines,
            maxLines: lines == 1 ? 1 : lines + 2,
            keyboardType: isPrice ? TextInputType.number : null,
            inputFormatters: isPrice
                ? [
                    FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
                    LengthLimitingTextInputFormatter(7),
                  ]
                : null,
            style: AppText.body.copyWith(fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintMaxLines: lines,
              suffixIconConstraints: const BoxConstraints(),
              suffixIcon: isPrice
                  ? Padding(
                      padding: const EdgeInsetsDirectional.only(end: 12),
                      child: Text('شيكل', style: AppText.small),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
