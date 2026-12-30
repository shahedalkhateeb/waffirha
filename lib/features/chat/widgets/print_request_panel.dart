import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/arabic_format.dart';
import '../../../core/widgets/buttons.dart';
import '../../../core/widgets/surfaces.dart';
import '../../../data/sample_data.dart';
import '../../../domain/entities/deal.dart';
import 'bottom_panel.dart';

enum _Step { closed, pickFile, details }

/// Attach a file, describe the job, then send the request.
class PrintRequestPanel extends StatefulWidget {
  const PrintRequestPanel({super.key, required this.onSend, required this.isBusy});

  final ValueChanged<DealRequest> onSend;
  final bool isBusy;

  @override
  State<PrintRequestPanel> createState() => _PrintRequestPanelState();
}

class _PrintRequestPanelState extends State<PrintRequestPanel> {
  final _details = TextEditingController(
    text: 'بدي نسخة واحدة بالألوان على ورق A4.\nقديش التكلفة ومتى بقدر أستلمها؟',
  );
  _Step _step = _Step.pickFile;
  Attachment? _file;
  String? _error;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _goTo(_Step step) => setState(() => _step = step);

  void _send() {
    final text = _details.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'اكتبي كيف بدك نطبع الملف.');
      return;
    }
    widget.onSend(DealRequest(message: text, file: _file));
  }

  @override
  Widget build(BuildContext context) => BottomPanel(
    children: switch (_step) {
      _Step.closed => [
        PrimaryButton('إرفاق ملف', icon: AppIcons.paperclip, onPressed: () => _goTo(_Step.pickFile)),
      ],
      _Step.pickFile => _pickFile(),
      _Step.details => _requestDetails(),
    },
  );

  List<Widget> _pickFile() => [
    Row(
      children: [
        const Icon(AppIcons.paperclip, size: 20, color: AppColors.primary),
        const SizedBox(width: 10),
        Text('إرفاق ملف', style: AppText.heading),
      ],
    ),
    const SizedBox(height: 14),
    Text('الملفات الأخيرة', style: AppText.small),
    const SizedBox(height: 10),
    // Connect the `file_picker` package here to read files from the device.
    AppCard(
      borderColor: AppColors.primaryBorder,
      padding: const EdgeInsets.all(12),
      onTap: () => setState(() {
        _file = SampleData.recentFile;
        _step = _Step.details;
      }),
      child: const _FileRow(
        file: SampleData.recentFile,
        trailing: Icon(AppIcons.circlePlus, size: 22, color: AppColors.primary),
      ),
    ),
    const SizedBox(height: 20),
    SoftButton('إلغاء', onPressed: () => _goTo(_Step.closed)),
  ];

  List<Widget> _requestDetails() => [
    Row(
      children: [
        Expanded(child: Text('تفاصيل الطلب', style: AppText.heading)),
        LinkButton('تغيير الملف', onPressed: () => _goTo(_Step.pickFile)),
      ],
    ),
    const SizedBox(height: 8),
    AppCard.muted(
      padding: const EdgeInsets.all(12),
      child: _FileRow(
        file: _file!,
        trailing: IconButton(
          tooltip: 'إزالة الملف',
          onPressed: () => _goTo(_Step.pickFile),
          icon: const Icon(AppIcons.close, size: 18, color: AppColors.muted),
        ),
      ),
    ),
    const SizedBox(height: 12),
    TextField(
      controller: _details,
      minLines: 2,
      maxLines: 4,
      style: AppText.body.copyWith(fontSize: 13),
      decoration: InputDecoration(errorText: _error),
    ),
    const SizedBox(height: 14),
    PrimaryButton('إرسال الطلب', icon: AppIcons.send, isLoading: widget.isBusy, onPressed: _send),
  ];
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.file, required this.trailing});

  final Attachment file;
  final Widget trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const IconTile(AppIcons.fileText),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(file.name, style: AppText.label),
            Text('${ArabicFormat.pages(file.pages)}  ·  ${file.kind}', style: AppText.small),
          ],
        ),
      ),
      trailing,
    ],
  );
}
