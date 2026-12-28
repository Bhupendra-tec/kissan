// Path: lib/features/weather/view/widgets/weather_alerts_banner.dart
// Feature: Weather Forecast (View Layer - Widgets)
// Description: Official Nepal DHM Weather Warning & Early Flood Alert Banner.

import 'package:flutter/material.dart';
import '../../model/weather_model.dart';

/// Official DHM Weather Warning & Alert Banner Widget
class WeatherAlertsBanner extends StatelessWidget {
  final List<WeatherAlert> alerts;

  const WeatherAlertsBanner({
    super.key,
    required this.alerts,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();

    final alert = alerts.first;
    final isWarning = alert.severity == 'Warning';

    final bgColor = isWarning ? const Color(0xFFFEF2F2) : const Color(0xFFEFF6FF);
    final borderColor = isWarning ? const Color(0xFFF87171) : const Color(0xFF93C5FD);
    final iconColor = isWarning ? const Color(0xFFDC2626) : const Color(0xFF2563EB);
    final titleColor = isWarning ? const Color(0xFF991B1B) : const Color(0xFF1E40AF);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isWarning ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                color: iconColor,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  alert.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  alert.severity.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            alert.description,
            style: TextStyle(
              fontSize: 12,
              color: titleColor.withValues(alpha: 0.9),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.phone_in_talk, size: 13, color: iconColor),
              const SizedBox(width: 4),
              Text(
                'DHM Emergency Hotline: ${alert.emergencyContact}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
