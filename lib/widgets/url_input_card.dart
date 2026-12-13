import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:trulink/theme/app_colors.dart';

/// Reusable URL input and scan trigger card used on the Home Dashboard and Scanner screen.
class UrlInputCard extends StatefulWidget {
  const UrlInputCard({
    super.key,
    required this.controller,
    required this.onScan,
    this.errorText,
    this.isScanning = false,
    this.showClearButton = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final VoidCallback onScan;
  final String? errorText;
  final bool isScanning;
  final bool showClearButton;
  final ValueChanged<String>? onChanged;

  @override
  State<UrlInputCard> createState() => _UrlInputCardState();
}

class _UrlInputCardState extends State<UrlInputCard> {
  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (!mounted) return;

    if (text == null || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Clipboard is empty.'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    widget.controller.text = text;
    widget.controller.selection = TextSelection.fromPosition(
      TextPosition(offset: text.length),
    );
    widget.onChanged?.call(text);
    setState(() {});
  }

  void _clearInput() {
    widget.controller.clear();
    widget.onChanged?.call('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasText = widget.controller.text.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: widget.controller,
            enabled: !widget.isScanning,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            onChanged: (value) {
              widget.onChanged?.call(value);
              setState(() {});
            },
            onSubmitted: (_) {
              if (!widget.isScanning) widget.onScan();
            },
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: 'Paste a URL to check its safety...',
              errorText: widget.errorText,
              prefixIcon: const Icon(
                Icons.link_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.showClearButton && hasText && !widget.isScanning)
                    IconButton(
                      tooltip: 'Clear input',
                      onPressed: _clearInput,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 18,
                      ),
                    ),
                  IconButton(
                    tooltip: 'Paste from clipboard',
                    onPressed: widget.isScanning ? null : _pasteFromClipboard,
                    icon: const Icon(
                      Icons.content_paste_rounded,
                      color: AppColors.accent,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: widget.isScanning ? null : widget.onScan,
            icon: widget.isScanning
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.shield_outlined, size: 19),
            label: Text(widget.isScanning ? 'Scanning URL...' : 'Scan URL'),
          ),
        ],
      ),
    );
  }
}
