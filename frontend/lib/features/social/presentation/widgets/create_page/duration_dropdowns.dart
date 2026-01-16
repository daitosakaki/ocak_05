// lib/features/social/presentation/pages/create_post/widgets/duration_dropdowns.dart

import 'package:flutter/material.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/utils/date_utils.dart';
import 'package:super_app/features/social/presentation/bloc/create_post/create_post_cubit.dart';

class DurationValueDropdown extends StatelessWidget {
  final int value;
  final DurationUnit unit;
  final ValueChanged<int> onChanged;

  const DurationValueDropdown({
    super.key,
    required this.value,
    required this.unit,
    required this.onChanged,
  });

  List<int> _getNumbers() {
    switch (unit) {
      case DurationUnit.minutes:
        return List.generate(60, (i) => i + 1);
      case DurationUnit.hours:
        return List.generate(23, (i) => i + 1);
      case DurationUnit.days:
        return List.generate(5, (i) => i + 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade900),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          menuMaxHeight: 200,
          items: _getNumbers().map((val) {
            return DropdownMenuItem(
              value: val,
              child: Text("$val"),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }
}

class DurationUnitDropdown extends StatelessWidget {
  final DurationUnit value;
  final ValueChanged<DurationUnit> onChanged;

  const DurationUnitDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade900),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<DurationUnit>(
          value: value,
          isExpanded: true,
          items: [
            DropdownMenuItem(
              value: DurationUnit.minutes,
              child: Text(t.strings.post.poll.minutes),
            ),
            DropdownMenuItem(
              value: DurationUnit.hours,
              child: Text(t.strings.post.poll.hours),
            ),
            DropdownMenuItem(
              value: DurationUnit.days,
              child: Text(t.strings.post.poll.days),
            ),
          ],
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ),
    );
  }
}