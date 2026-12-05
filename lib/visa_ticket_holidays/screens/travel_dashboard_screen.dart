import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/widgets/premium_dashboard_widgets.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/flight_booking_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/holiday_package_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/travel_document_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/models/visa_application_model.dart';
import 'package:bliss_mobile/visa_ticket_holidays/services/travel_portal_service.dart';

class TravelDashboardScreen extends StatefulWidget {
  const TravelDashboardScreen({super.key});

  @override
  State<TravelDashboardScreen> createState() => _TravelDashboardScreenState();
}

class _TravelDashboardScreenState extends State<TravelDashboardScreen> {
  final TravelPortalService _service = TravelPortalService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.surface,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Visa and travel services',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Flights, holidays and travel documents are being prepared.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder(
        future: Future.wait([
          _service.fetchVisaApplications(),
          _service.fetchUpcomingFlights(),
          _service.fetchHolidayPackages(),
          _service.fetchDocuments(),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData) {
            return Center(
              child: PremiumDashboardCard(
                child: Text('No travel data available yet.'),
              ),
            );
          }

          final results = snapshot.data as List<dynamic>?;
          if (results == null || results.length < 4) {
            return Center(
              child: PremiumDashboardCard(
                child: Text('No travel data available yet.'),
              ),
            );
          }

          final visaApplications = results[0] as List<VisaApplicationModel>;
          final flights = results[1] as List<FlightBookingModel>;
          final packages = results[2] as List<HolidayPackageModel>;
          final documents = results[3] as List<TravelDocumentModel>;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Premium Hero Section
                PremiumHeroSection(
                  title: 'Visa applications',
                  subtitle: 'Flights, holiday packages and travel documents '
                      'are not available right now. We will notify you when '
                      'they become available.',
                  accentColor: BrandColors.blue,
                ),
                const SizedBox(height: 28),

                // Travel Stats Grid
                PremiumDataGrid(
                  crossAxisCount: 2,
                  spacing: 14,
                  children: [
                    PremiumStatCard(
                      label: 'Visa Applications',
                      value: '${visaApplications.length}',
                      icon: Icons.description_outlined,
                      iconColor: BrandColors.blue,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Upcoming Flights',
                      value: '${flights.length}',
                      icon: Icons.flight_takeoff_outlined,
                      iconColor: BrandColors.green,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Holiday Packages',
                      value: '${packages.length}',
                      icon: Icons.beach_access_outlined,
                      iconColor: BrandColors.blue,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                    PremiumStatCard(
                      label: 'Documents',
                      value: '${documents.length}',
                      icon: Icons.folder_open_outlined,
                      iconColor: BrandColors.green,
                      backgroundColor: Theme.of(context).colorScheme.surface,
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Visa Applications Section
                PremiumSectionHeader(
                  title: 'Visa Applications',
                  subtitle: 'Review progress and staff assignments',
                  icon: Icons.description_outlined,
                ),
                const SizedBox(height: 16),
                if (visaApplications.isEmpty)
                  PremiumDashboardCard(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No visa applications yet.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: visaApplications.map((app) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PremiumListItem(
                          title: app.applicantName,
                          subtitle:
                              '${app.destinationCountry} • ${app.visaType}',
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: BrandColors.blue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.description_outlined,
                              color: BrandColors.blue,
                              size: 20,
                            ),
                          ),
                          trailing: PremiumBadge(
                            label: app.status,
                            backgroundColor: BrandColors.blue.withOpacity(0.15),
                            textColor: BrandColors.blue,
                          ),
                          showDivider: false,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 28),

                // Upcoming Flights Section
                PremiumSectionHeader(
                  title: 'Upcoming Flights',
                  subtitle: 'Track bookings and ticket status',
                  icon: Icons.flight_takeoff_outlined,
                ),
                const SizedBox(height: 16),
                if (flights.isEmpty)
                  PremiumDashboardCard(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No upcoming flights.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: flights.map((flight) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PremiumListItem(
                          title: '${flight.airline} • ${flight.flightNumber}',
                          subtitle:
                              '${flight.departureAirport} → ${flight.arrivalAirport}',
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: BrandColors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.flight_takeoff_outlined,
                              color: BrandColors.green,
                              size: 20,
                            ),
                          ),
                          trailing: Text(
                            flight.status,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          showDivider: false,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 28),

                // Holiday Packages Section
                PremiumSectionHeader(
                  title: 'Holiday Packages',
                  subtitle: 'Explore curated packages for every destination',
                  icon: Icons.beach_access_outlined,
                ),
                const SizedBox(height: 16),
                if (packages.isEmpty)
                  PremiumDashboardCard(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No holiday packages available.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  GridView.count(
                    crossAxisCount: 1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    children: packages
                        .map((pkg) => PremiumFeatureCard(
                              title: pkg.name,
                              description:
                                  '${pkg.destination} • ${pkg.duration} days',
                              icon: Icons.beach_access_outlined,
                              backgroundColor: Theme.of(context).colorScheme.surface,
                              isHighlighted: false,
                              onTap: () {},
                            ))
                        .toList(),
                  ),
                const SizedBox(height: 28),

                // Travel Documents Section
                PremiumSectionHeader(
                  title: 'Travel Documents',
                  subtitle:
                      'Keep passports, tickets and approvals in one place',
                  icon: Icons.folder_open_outlined,
                ),
                const SizedBox(height: 16),
                if (documents.isEmpty)
                  PremiumDashboardCard(
                    backgroundColor: Theme.of(context).colorScheme.surface,
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No documents uploaded yet.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  Column(
                    children: documents.map((doc) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PremiumListItem(
                          title: doc.title,
                          subtitle: doc.type,
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: BrandColors.green.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.file_present_outlined,
                              color: BrandColors.green,
                              size: 20,
                            ),
                          ),
                          trailing: Icon(
                            Icons.download_outlined,
                            color: BrandColors.green,
                            size: 20,
                          ),
                          showDivider: false,
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
