import 'package:flutter/material.dart';

/// Labeled slider with optional color indicator dot and formatted value label.
class LabeledSlider extends StatelessWidget {
  const LabeledSlider({
    super.key,
    required this.sliderKey,
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.divisions,
    this.accentColor,
    this.enabled = true,
  });

  final Key sliderKey;
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final Color? accentColor;
  final bool enabled;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            if (accentColor != null) ...<Widget>[
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(label, style: theme.textTheme.bodyMedium),
            ),
            const SizedBox(width: 8),
            Text(valueText, style: theme.textTheme.labelMedium),
          ],
        ),
        Slider(
          key: sliderKey,
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: accentColor,
          onChanged: enabled ? onChanged : null,
        ),
      ],
    );
  }
}
