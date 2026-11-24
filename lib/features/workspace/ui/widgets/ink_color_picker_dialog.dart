import 'package:flutter/material.dart';
import 'package:handwrite_app/common/utils/color_utils.dart';
import 'package:handwrite_app/common/utils/context_extension.dart';

enum _HexValidationError { invalidLength, invalidChars }

/// Lightweight HSV + HEX custom ink color picker dialog.
class InkColorPickerDialog extends StatefulWidget {
  const InkColorPickerDialog({
    super.key,
    required this.initialColor,
  });

  final Color initialColor;

  @override
  State<InkColorPickerDialog> createState() => _InkColorPickerDialogState();
}

class _InkColorPickerDialogState extends State<InkColorPickerDialog> {
  late HSVColor _hsv;
  late TextEditingController _hexController;
  _HexValidationError? _hexError;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
    _hexController = TextEditingController(text: colorToHex(_hsv.toColor()));
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  void _updateHsv(HSVColor next) {
    setState(() {
      _hsv = next;
      _hexError = null;
      _hexController.text = colorToHex(next.toColor());
    });
  }

  void _onHexChanged(String value) {
    final clean = value.trim().replaceFirst('#', '');
    if (clean.length != 6) {
      setState(() => _hexError = _HexValidationError.invalidLength);
      return;
    }
    final parsed = int.tryParse(clean, radix: 16);
    if (parsed == null) {
      setState(() => _hexError = _HexValidationError.invalidChars);
      return;
    }
    setState(() {
      _hsv = HSVColor.fromColor(Color(0xFF000000 | parsed));
      _hexError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = _hsv.toColor();
    final r = (color.r * 255).round();
    final g = (color.g * 255).round();
    final b = (color.b * 255).round();

    final errorText = switch (_hexError) {
      _HexValidationError.invalidLength => l10n.inkPickerHexLengthError,
      _HexValidationError.invalidChars => l10n.inkPickerHexInvalidError,
      null => null,
    };

    return AlertDialog(
      title: Text(l10n.inkPickerDialogTitle),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                height: 52,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.colorScheme.outlineVariant,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  l10n.inkPickerPreviewLabel(colorToHex(color), r, g, b),
                  style: TextStyle(
                    color: color.computeLuminance() > 0.45
                        ? Colors.black87
                        : Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.inkPickerHue(_hsv.hue.round())),
              Slider(
                value: _hsv.hue,
                max: 360,
                onChanged: (v) => _updateHsv(_hsv.withHue(v)),
              ),
              Text(l10n.inkPickerSaturation((_hsv.saturation * 100).round())),
              Slider(
                value: _hsv.saturation,
                onChanged: (v) => _updateHsv(_hsv.withSaturation(v)),
              ),
              Text(l10n.inkPickerValue((_hsv.value * 100).round())),
              Slider(
                value: _hsv.value,
                onChanged: (v) => _updateHsv(_hsv.withValue(v)),
              ),
              const SizedBox(height: 8),
              TextField(
                key: const Key('ink_color_hex_field'),
                controller: _hexController,
                decoration: InputDecoration(
                  labelText: l10n.inkPickerHexLabel,
                  border: const OutlineInputBorder(),
                  isDense: true,
                  errorText: errorText,
                ),
                onChanged: _onHexChanged,
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('ink_color_apply_btn'),
          onPressed: _hexError == null
              ? () => Navigator.of(context).pop(_hsv.toColor())
              : null,
          child: Text(l10n.select),
        ),
      ],
    );
  }
}
