import 'package:flutter/material.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';

class BottomTextFormField extends StatefulWidget {
  final bool isLoading;
  final Function(String) onSendMessage;

  const BottomTextFormField({super.key, required this.isLoading, required this.onSendMessage});

  @override
  State<BottomTextFormField> createState() => _BottomTextFormFieldState();
}

class _BottomTextFormFieldState extends State<BottomTextFormField> {
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _textController,
        builder: (context, value, child) {
          final isTextEmpty = value.text.trim().isEmpty;

          return TextField(
            autofocus: false,
            controller: _textController,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "Fikrini belirt...",
              hintStyle: TextStyle(color: AppColors.subtitleGrey),
              filled: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              suffixIcon: widget.isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: SizedBox(width: 20, height: 20, child: AppIndicator()),
                    )
                  : IconButton(
                      icon: Icon(AppIcons.send, color: isTextEmpty ? AppColors.subtitleGrey : AppColors.primary),
                      onPressed: isTextEmpty
                          ? null
                          : () {
                              final text = value.text.trim();
                              if (text.isNotEmpty) {
                                widget.onSendMessage(text);
                                _textController.clear();
                              }
                            },
                    ),
            ),
          );
        },
      ),
    );
  }
}
