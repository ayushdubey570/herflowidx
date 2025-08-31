import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class NotesInput extends StatefulWidget {
  final String notes;
  final Function(String) onNotesChanged;

  const NotesInput({
    Key? key,
    required this.notes,
    required this.onNotesChanged,
  }) : super(key: key);

  @override
  State<NotesInput> createState() => _NotesInputState();
}

class _NotesInputState extends State<NotesInput> {
  late TextEditingController _notesController;
  final int maxCharacters = 500;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.notes);
    _notesController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _notesController.removeListener(_onTextChanged);
    _notesController.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    widget.onNotesChanged(_notesController.text);
  }

  @override
  Widget build(BuildContext context) {
    final remainingCharacters = maxCharacters - _notesController.text.length;
    final isNearLimit = remainingCharacters <= 50;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daily Notes',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 2.h),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            controller: _notesController,
            maxLines: 4,
            maxLength: maxCharacters,
            decoration: InputDecoration(
              hintText:
                  'How are you feeling today? Any symptoms or observations...',
              hintStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(4.w),
              counterText: '',
            ),
            style: AppTheme.lightTheme.textTheme.bodyMedium,
            textInputAction: TextInputAction.newline,
          ),
        ),
        SizedBox(height: 1.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Auto-saved',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '$remainingCharacters characters remaining',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isNearLimit
                    ? AppTheme.lightTheme.colorScheme.error
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: isNearLimit ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
