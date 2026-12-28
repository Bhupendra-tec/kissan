// Path: lib/features/weather/view/weather_screen.dart
// Feature: Weather Forecast (View Layer - Main Screen)
// Description: Main Weather Forecast screen featuring district picker, hourly/daily forecasts, DHM alerts, & farming insights.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../kyc/shared/theme/kyc_theme.dart';
import '../model/nepal_locations.dart';
import '../viewmodel/weather_provider.dart';
import 'widgets/farming_insights_card.dart';
import 'widgets/weather_alerts_banner.dart';
import 'widgets/weather_current_card.dart';
import 'widgets/weather_daily_view.dart';
import 'widgets/weather_hourly_view.dart';

/// Main Weather Forecast Screen UI
class WeatherScreen extends StatelessWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<WeatherProvider>(
      create: (_) => WeatherProvider(),
      child: Scaffold(
        backgroundColor: KYCDashboardTheme.lightBg,
        body: SafeArea(
          child: Column(
            children: [
              // Top Curved Header
              Consumer<WeatherProvider>(
                builder: (context, provider, child) {
                  return Container(
                    padding: const EdgeInsets.only(left: 12, right: 16, top: 12, bottom: 16),
                    decoration: const BoxDecoration(
                      color: KYCDashboardTheme.primaryBlue,
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back, color: Colors.white),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Kissan Weather Forecast',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Real-time Nepal DHM & Open-Meteo data',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.refresh, color: Colors.white),
                              onPressed: () => provider.refreshWeather(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // District Location Selector Button
                        GestureDetector(
                          onTap: () => _showLocationPicker(context, provider),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.white30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, color: Colors.amberAccent, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      provider.selectedLocation.displayName,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(Icons.arrow_drop_down, color: Colors.white),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Weather Body Content
              Expanded(
                child: Consumer<WeatherProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: KYCDashboardTheme.primaryBlue,
                        ),
                      );
                    }

                    if (provider.errorMessage != null && provider.weatherBundle == null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              provider.errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: KYCDashboardTheme.textMuted),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => provider.loadWeather(forceRefresh: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: KYCDashboardTheme.primaryBlue,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Retry Connection'),
                            ),
                          ],
                        ),
                      );
                    }

                    final bundle = provider.weatherBundle!;

                    return RefreshIndicator(
                      onRefresh: () => provider.refreshWeather(),
                      color: KYCDashboardTheme.primaryBlue,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Current Weather Card
                            WeatherCurrentCard(
                              currentWeather: bundle.current,
                              locationName: bundle.location.displayName,
                              isOfflineCached: bundle.isOfflineCached,
                            ),

                            // DHM Weather Alert Banner
                            WeatherAlertsBanner(alerts: bundle.alerts),

                            // Hourly Forecast
                            WeatherHourlyView(hourlyForecasts: bundle.hourly),

                            // Farming Weather Insights
                            FarmingInsightsCard(insights: bundle.insights),

                            // 7-Day Multi-Day Forecast
                            WeatherDailyView(dailyForecasts: bundle.daily),

                            const Center(
                              child: Padding(
                                padding: EdgeInsets.only(top: 8.0, bottom: 24.0),
                                child: Text(
                                  'Source: Nepal DHM Bulletins & Open-Meteo Weather API',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: KYCDashboardTheme.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLocationPicker(BuildContext context, WeatherProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select Nepal District / Region',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: KYCDashboardTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: NepalLocation.nepalLocations.length,
                  itemBuilder: (context, index) {
                    final loc = NepalLocation.nepalLocations[index];
                    final isSelected = loc.district == provider.selectedLocation.district;

                    return ListTile(
                      title: Text(
                        loc.displayName,
                        style: TextStyle(
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? KYCDashboardTheme.primaryBlue : KYCDashboardTheme.textDark,
                        ),
                      ),
                      trailing: isSelected ? const Icon(Icons.check_circle, color: KYCDashboardTheme.primaryBlue) : null,
                      onTap: () {
                        provider.selectLocation(loc);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
