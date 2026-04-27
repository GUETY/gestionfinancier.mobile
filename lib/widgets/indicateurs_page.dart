import 'package:flutter/material.dart';

class IndicateursPage extends StatelessWidget {
  final int actif;
  final int total;
  final Function(int)? onTap;

  const IndicateursPage({
    super.key,
    required this.actif,
    required this.total,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        total,
        (index) => GestureDetector(
          onTap: onTap != null ? () => onTap!(index) : null,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: actif == index ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: actif == index
                  ? Theme.of(context).primaryColor
                  : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

