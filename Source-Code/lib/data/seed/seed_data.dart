import '../models/app_settings.dart';
import '../models/how_to_guide.dart';
import '../models/mechanic.dart';
import '../models/service_record.dart';
import '../models/service_reminder.dart';
import '../models/vehicle.dart';

/// Curated sample data loaded on first launch.
/// All shops, prices and logs are illustrative sample data that users can edit locally.
abstract final class SeedData {
  static GarageSeed build({DateTime? now}) {
    final DateTime today = now ?? DateTime.now();
    DateTime day(int offset) =>
        DateTime(today.year, today.month, today.day).add(Duration(days: offset));

    final Vehicle bike = Vehicle(
      id: 'veh-thunder-150',
      name: 'Thunder 150',
      type: VehicleType.motorcycle,
      makeModel: 'Bajaj Pulsar 150',
      year: 2021,
      engineCc: 150,
      plateNumber: 'TN 09 AB 4217',
      odometerKm: 18450,
      avgDailyKm: 28,
      frontTyrePsi: 30,
      rearTyrePsi: 32,
      updatedAt: day(-2),
    );

    final Vehicle scooter = Vehicle(
      id: 'veh-city-glide-125',
      name: 'City Glide 125',
      type: VehicleType.scooter,
      makeModel: 'Honda Activa 125',
      year: 2023,
      engineCc: 125,
      plateNumber: 'TN 09 CD 8820',
      odometerKm: 7620,
      avgDailyKm: 18,
      frontTyrePsi: 28,
      rearTyrePsi: 30,
      updatedAt: day(-1),
    );

    final List<ServiceReminder> reminders = <ServiceReminder>[
      ServiceReminder(
        id: 'rem-bike-chain',
        vehicleId: bike.id,
        category: ServiceCategory.chainLube,
        title: 'Clean & lube chain',
        intervalKm: 500,
        intervalDays: 20,
        lastServiceKm: 18100,
        lastServiceDate: day(-12),
        leadKm: 200,
        leadDays: 7,
      ),
      ServiceReminder(
        id: 'rem-bike-oil',
        vehicleId: bike.id,
        category: ServiceCategory.oilChange,
        title: 'Engine oil & filter',
        intervalKm: 3000,
        intervalDays: 90,
        lastServiceKm: 16000,
        lastServiceDate: day(-75),
        leadKm: 300,
        leadDays: 10,
      ),
      ServiceReminder(
        id: 'rem-bike-brakes',
        vehicleId: bike.id,
        category: ServiceCategory.brakeCheck,
        title: 'Brake pads & fluid check',
        intervalKm: 4000,
        intervalDays: 180,
        lastServiceKm: 15000,
        lastServiceDate: day(-190),
        leadKm: 400,
        leadDays: 14,
      ),
      ServiceReminder(
        id: 'rem-bike-tyres',
        vehicleId: bike.id,
        category: ServiceCategory.tyreHealth,
        title: 'Tyre pressure & tread',
        intervalKm: 10000,
        intervalDays: 365,
        lastServiceKm: 15000,
        lastServiceDate: day(-90),
        leadKm: 600,
        leadDays: 30,
      ),
      ServiceReminder(
        id: 'rem-scoot-chain',
        vehicleId: scooter.id,
        category: ServiceCategory.chainLube,
        title: 'Drive belt & CVT check',
        intervalKm: 600,
        intervalDays: 30,
        lastServiceKm: 7200,
        lastServiceDate: day(-12),
        leadKm: 200,
        leadDays: 7,
      ),
      ServiceReminder(
        id: 'rem-scoot-oil',
        vehicleId: scooter.id,
        category: ServiceCategory.oilChange,
        title: 'Engine oil change',
        intervalKm: 2000,
        intervalDays: 90,
        lastServiceKm: 6000,
        lastServiceDate: day(-70),
        leadKm: 250,
        leadDays: 10,
      ),
      ServiceReminder(
        id: 'rem-scoot-brakes',
        vehicleId: scooter.id,
        category: ServiceCategory.brakeCheck,
        title: 'Brake shoe & cable check',
        intervalKm: 3000,
        intervalDays: 150,
        lastServiceKm: 5000,
        lastServiceDate: day(-100),
        leadKm: 300,
        leadDays: 14,
      ),
      ServiceReminder(
        id: 'rem-scoot-tyres',
        vehicleId: scooter.id,
        category: ServiceCategory.tyreHealth,
        title: 'Tyre pressure & tread',
        intervalKm: 8000,
        intervalDays: 365,
        lastServiceKm: 4000,
        lastServiceDate: day(-200),
        leadKm: 400,
        leadDays: 30,
      ),
    ];

    final List<ServiceRecord> records = <ServiceRecord>[
      ServiceRecord(
        id: 'rec-1',
        vehicleId: bike.id,
        category: ServiceCategory.chainLube,
        title: 'Chain cleaning & lube',
        performedAt: day(-12),
        odometerKm: 18100,
        cost: 350,
        mechanicName: 'Suresh Auto Works',
        notes: 'Chain tension adjusted, sprocket teeth clean.',
      ),
      ServiceRecord(
        id: 'rec-2',
        vehicleId: bike.id,
        category: ServiceCategory.oilChange,
        title: '20W-40 synthetic oil + filter',
        performedAt: day(-75),
        odometerKm: 16000,
        cost: 1150,
        mechanicName: 'Suresh Auto Works',
        notes: 'Oil filter replaced.',
      ),
      ServiceRecord(
        id: 'rec-3',
        vehicleId: bike.id,
        category: ServiceCategory.tyreHealth,
        title: 'Tyre pressure & rotation check',
        performedAt: day(-90),
        odometerKm: 15000,
        cost: 200,
        mechanicName: 'Self service',
        tyrePsi: 32,
        tyreTreadMm: 5.2,
      ),
      ServiceRecord(
        id: 'rec-4',
        vehicleId: scooter.id,
        category: ServiceCategory.oilChange,
        title: '10W-30 oil change',
        performedAt: day(-70),
        odometerKm: 6000,
        cost: 750,
        mechanicName: 'City Scooter Care',
        notes: 'Air filter cleaned.',
      ),
      ServiceRecord(
        id: 'rec-5',
        vehicleId: scooter.id,
        category: ServiceCategory.chainLube,
        title: 'CVT belt inspection',
        performedAt: day(-12),
        odometerKm: 7200,
        cost: 450,
        mechanicName: 'City Scooter Care',
        notes: 'Belt in good condition, no cracks.',
      ),
    ];

    final AppSettings settings = AppSettings(
      themeMode: AppThemeMode.system,
      activeVehicleId: bike.id,
      distanceUnit: DistanceUnit.km,
      currencySymbol: '₹',
      remindersEnabled: true,
      defaultLeadKm: 200,
      defaultLeadDays: 7,
      favoriteMechanicIds: const <String>['mech-suresh'],
      completedGuideSteps: const <String, List<int>>{},
    );

    return GarageSeed(
      vehicles: <Vehicle>[bike, scooter],
      reminders: reminders,
      records: records,
      settings: settings,
    );
  }

  static const List<HowToGuide> guides = <HowToGuide>[
    HowToGuide(
      id: 'guide-chain',
      title: 'Clean & lubricate a bike chain',
      category: ServiceCategory.chainLube,
      supportedTypes: <VehicleType>[VehicleType.motorcycle],
      difficulty: 'Easy',
      durationMin: 20,
      estSavingAmount: 300,
      videoUrl:
          'https://www.youtube.com/results?search_query=motorcycle+chain+cleaning+and+lubing',
      summary:
          'A clean, well-lubed chain lasts longer and protects your sprockets. Do this every 500 km or after a rainy ride.',
      tools: <String>[
        'Chain cleaner or kerosene',
        'Chain brush / old toothbrush',
        'Chain lube (or gear oil)',
        'Nitrile gloves & old cloth',
        'Paddock stand (optional)',
      ],
      steps: <GuideStep>[
        GuideStep(
          title: 'Let the exhaust cool and lift the bike',
          detail:
              'Switch off the engine, wait 10 minutes, and support the bike on a stand or centre stand.',
        ),
        GuideStep(
          title: 'Scrub the chain thoroughly',
          detail:
              'Spray cleaner along the lower run while rotating the rear wheel. Brush off grime between the links and wipe dry.',
        ),
        GuideStep(
          title: 'Apply lube to the inner O-rings',
          detail:
              'Spray lube on the inside of the chain while slowly turning the wheel. Avoid overspraying the tyre or rim.',
        ),
        GuideStep(
          title: 'Wipe excess and check slack',
          detail:
              'Wait 5 minutes, wipe off drips, then check chain slack (usually 20–30 mm at the mid-point) and log the service.',
        ),
      ],
    ),
    HowToGuide(
      id: 'guide-oil',
      title: 'Engine oil & filter change at home',
      category: ServiceCategory.oilChange,
      supportedTypes: <VehicleType>[VehicleType.motorcycle, VehicleType.scooter],
      difficulty: 'Moderate',
      durationMin: 35,
      estSavingAmount: 400,
      videoUrl:
          'https://www.youtube.com/results?search_query=motorcycle+scooter+engine+oil+change+how+to',
      summary:
          'Fresh oil is the cheapest insurance for your engine. Use the grade and quantity listed in your owner’s manual.',
      tools: <String>[
        'Correct grade engine oil (see manual)',
        'Oil filter / strainer',
        'Drain pan & funnel',
        'Wrench / drain bolt tool',
        'New drain bolt washer',
      ],
      steps: <GuideStep>[
        GuideStep(
          title: 'Warm the engine briefly',
          detail:
              'Run the engine for 2–3 minutes so the oil flows easily, then switch it off and put the bike upright.',
        ),
        GuideStep(
          title: 'Drain the old oil',
          detail:
              'Place the pan under the drain bolt, remove the bolt carefully, and let the oil drain fully for 5 minutes.',
        ),
        GuideStep(
          title: 'Replace filter and washer',
          detail:
              'Fit a new filter (or clean the scooter strainer) and a fresh crush washer. Refit the drain bolt snugly, not overtightened.',
        ),
        GuideStep(
          title: 'Refill and verify level',
          detail:
              'Pour in the specified amount, start the engine for 30 seconds, wait 2 minutes, and check the dipstick or sight glass.',
        ),
      ],
    ),
    HowToGuide(
      id: 'guide-brakes',
      title: 'Quick brake pad, cable & fluid check',
      category: ServiceCategory.brakeCheck,
      supportedTypes: <VehicleType>[VehicleType.motorcycle, VehicleType.scooter],
      difficulty: 'Easy',
      durationMin: 15,
      estSavingAmount: 250,
      videoUrl:
          'https://www.youtube.com/results?search_query=motorcycle+brake+pad+inspection+how+to',
      summary:
          'Inspect pads and lever feel before every long ride. Catching worn pads early saves discs and prevents breakdowns.',
      tools: <String>[
        'Torch / phone light',
        'Clean cloth',
        'Brake fluid (DOT 3/4 as specified)',
        '10 mm spanner for cable adjuster',
      ],
      steps: <GuideStep>[
        GuideStep(
          title: 'Check pad thickness',
          detail:
              'Shine a light at the caliper or drum. Replace pads below 2 mm of friction material; never ride on metal-backed pads.',
        ),
        GuideStep(
          title: 'Test lever feel and free play',
          detail:
              'Squeeze the lever: it should feel firm with 10–15 mm free play. Adjust the cable nut if it has become loose.',
        ),
        GuideStep(
          title: 'Inspect fluid level (disc brakes)',
          detail:
              'Keep the master cylinder between MIN and MAX. Only use the DOT grade printed on the cap.',
        ),
        GuideStep(
          title: 'Quick low-speed stop test',
          detail:
              'Test brakes at walking speed in a safe area before riding in traffic, then log the check.',
        ),
      ],
    ),
    HowToGuide(
      id: 'guide-tyres',
      title: 'Tyre pressure, tread & puncture check',
      category: ServiceCategory.tyreHealth,
      supportedTypes: <VehicleType>[VehicleType.motorcycle, VehicleType.scooter],
      difficulty: 'Easy',
      durationMin: 12,
      estSavingAmount: 200,
      videoUrl:
          'https://www.youtube.com/results?search_query=motorcycle+tyre+pressure+tread+check+puncture+repair',
      summary:
          'Correct PSI improves mileage, grip and tyre life. Check both tyres weekly when cold.',
      tools: <String>[
        'Digital or analogue pressure gauge',
        'Air pump / compressor',
        'Coins or tread depth gauge',
        'Soapy water (leak check)',
      ],
      steps: <GuideStep>[
        GuideStep(
          title: 'Measure pressure when cold',
          detail:
              'Check before riding (or 3+ hours after a ride) and match the PSI on the swingarm sticker or owner’s manual.',
        ),
        GuideStep(
          title: 'Inspect tread depth & wear',
          detail:
              'Look for uneven wear, cuts,embedded nails, or tread worn below 2 mm. Replace tyres that show cords or bulges.',
        ),
        GuideStep(
          title: 'Inspect valves and sidewalls',
          detail:
              'Check that valve caps are fitted and spray soapy water on the rim/valve to spot slow leaks.',
        ),
        GuideStep(
          title: 'Top up and log PSI',
          detail:
              'Inflate to the recommended front and rear PSI, then record the reading in BikeBuddyGarage.',
        ),
      ],
    ),
    HowToGuide(
      id: 'guide-scooter-belt',
      title: 'Scooter drive belt & air filter care',
      category: ServiceCategory.general,
      supportedTypes: <VehicleType>[VehicleType.scooter],
      difficulty: 'Moderate',
      durationMin: 30,
      estSavingAmount: 550,
      videoUrl:
          'https://www.youtube.com/results?search_query=scooter+CVT+drive+belt+and+air+filter+cleaning',
      summary:
          'A clean air filter and healthy CVT belt keep scooter pickup smooth and fuel economy high.',
      tools: <String>[
        'Phillips & 10 mm socket set',
        'Soft brush & compressed air',
        'Clean cloth',
        'Replacement air filter (if clogged)',
      ],
      steps: <GuideStep>[
        GuideStep(
          title: 'Open the air filter box',
          detail:
              'Remove the side panel/floorboard cover and unscrew the air filter housing. Note screw positions.',
        ),
        GuideStep(
          title: 'Clean or replace the filter',
          detail:
              'Gently brush off dust; replace the element if it is oil-soaked or torn. Never run without a filter.',
        ),
        GuideStep(
          title: 'Inspect the CVT belt',
          detail:
              'Open the transmission cover and look for cracks, glazing, or fraying. Replace if width is below the service limit.',
        ),
        GuideStep(
          title: 'Reassemble and test ride',
          detail:
              'Refit all covers evenly, start the scooter, and listen for rattles before riding.',
        ),
      ],
    ),
  ];

  static const List<Mechanic> mechanics = <Mechanic>[
    Mechanic(
      id: 'mech-suresh',
      name: 'Suresh Auto Works',
      area: 'Anna Nagar · 2.4 km',
      distanceKm: 2.4,
      rating: 4.8,
      reviewCount: 214,
      phone: '+91 90000 00001',
      hours: 'Mon–Sat · 9:00 AM – 8:00 PM',
      verified: true,
      specialties: <ServiceCategory>[
        ServiceCategory.oilChange,
        ServiceCategory.chainLube,
        ServiceCategory.brakeCheck,
      ],
      priceEstimates: <PriceEstimateItem>[
        PriceEstimateItem(
          jobName: 'Chain clean & lube',
          category: ServiceCategory.chainLube,
          scooterMin: 200,
          scooterMax: 300,
          motorcycleMin: 250,
          motorcycleMax: 400,
          includesParts: true,
        ),
        PriceEstimateItem(
          jobName: 'Engine oil + filter',
          category: ServiceCategory.oilChange,
          scooterMin: 550,
          scooterMax: 850,
          motorcycleMin: 850,
          motorcycleMax: 1400,
          includesParts: true,
        ),
        PriceEstimateItem(
          jobName: 'Brake pad inspection / replace',
          category: ServiceCategory.brakeCheck,
          scooterMin: 350,
          scooterMax: 650,
          motorcycleMin: 450,
          motorcycleMax: 900,
          includesParts: false,
        ),
        PriceEstimateItem(
          jobName: 'Tyre pressure & puncture fix',
          category: ServiceCategory.tyreHealth,
          scooterMin: 120,
          scooterMax: 250,
          motorcycleMin: 150,
          motorcycleMax: 300,
          includesParts: false,
        ),
      ],
    ),
    Mechanic(
      id: 'mech-city-scooter',
      name: 'City Scooter Care',
      area: 'Kilpauk · 3.8 km',
      distanceKm: 3.8,
      rating: 4.7,
      reviewCount: 168,
      phone: '+91 90000 00002',
      hours: 'Mon–Sun · 8:30 AM – 9:00 PM',
      verified: true,
      specialties: <ServiceCategory>[
        ServiceCategory.oilChange,
        ServiceCategory.general,
        ServiceCategory.tyreHealth,
      ],
      priceEstimates: <PriceEstimateItem>[
        PriceEstimateItem(
          jobName: 'CVT belt & drive check',
          category: ServiceCategory.chainLube,
          scooterMin: 300,
          scooterMax: 550,
          motorcycleMin: 250,
          motorcycleMax: 400,
          includesParts: false,
        ),
        PriceEstimateItem(
          jobName: 'Engine oil + air filter',
          category: ServiceCategory.oilChange,
          scooterMin: 650,
          scooterMax: 950,
          motorcycleMin: 900,
          motorcycleMax: 1450,
          includesParts: true,
        ),
        PriceEstimateItem(
          jobName: 'Tyre change (per tyre)',
          category: ServiceCategory.tyreHealth,
          scooterMin: 1400,
          scooterMax: 2200,
          motorcycleMin: 1800,
          motorcycleMax: 2900,
          includesParts: true,
        ),
      ],
    ),
    Mechanic(
      id: 'mech-ride-right',
      name: 'RideRight Garage',
      area: 'Nungambakkam · 5.1 km',
      distanceKm: 5.1,
      rating: 4.9,
      reviewCount: 302,
      phone: '+91 90000 00003',
      hours: 'Tue–Sun · 10:00 AM – 8:00 PM',
      verified: true,
      specialties: <ServiceCategory>[
        ServiceCategory.brakeCheck,
        ServiceCategory.tyreHealth,
        ServiceCategory.general,
      ],
      priceEstimates: <PriceEstimateItem>[
        PriceEstimateItem(
          jobName: 'Brake overhaul (pads + fluid)',
          category: ServiceCategory.brakeCheck,
          scooterMin: 650,
          scooterMax: 1100,
          motorcycleMin: 900,
          motorcycleMax: 1600,
          includesParts: false,
        ),
        PriceEstimateItem(
          jobName: 'Tyre rotation & balance',
          category: ServiceCategory.tyreHealth,
          scooterMin: 250,
          scooterMax: 400,
          motorcycleMin: 300,
          motorcycleMax: 500,
          includesParts: false,
        ),
        PriceEstimateItem(
          jobName: 'Full periodic service',
          category: ServiceCategory.general,
          scooterMin: 1400,
          scooterMax: 2200,
          motorcycleMin: 1900,
          motorcycleMax: 3000,
          includesParts: true,
        ),
      ],
    ),
    Mechanic(
      id: 'mech-venkat',
      name: 'Venkat Two-Wheeler Point',
      area: 'Egmore · 6.2 km',
      distanceKm: 6.2,
      rating: 4.5,
      reviewCount: 97,
      phone: '+91 90000 00004',
      hours: 'Mon–Sat · 9:00 AM – 7:30 PM',
      verified: false,
      specialties: <ServiceCategory>[
        ServiceCategory.chainLube,
        ServiceCategory.oilChange,
        ServiceCategory.general,
      ],
      priceEstimates: <PriceEstimateItem>[
        PriceEstimateItem(
          jobName: 'Chain clean & lube',
          category: ServiceCategory.chainLube,
          scooterMin: 150,
          scooterMax: 250,
          motorcycleMin: 200,
          motorcycleMax: 350,
          includesParts: true,
        ),
        PriceEstimateItem(
          jobName: 'Engine oil change',
          category: ServiceCategory.oilChange,
          scooterMin: 500,
          scooterMax: 800,
          motorcycleMin: 750,
          motorcycleMax: 1250,
          includesParts: true,
        ),
      ],
    ),
    Mechanic(
      id: 'mech-apex-moto',
      name: 'Apex Moto Clinic',
      area: 'T. Nagar · 8.0 km',
      distanceKm: 8.0,
      rating: 4.8,
      reviewCount: 411,
      phone: '+91 90000 00005',
      hours: 'Mon–Sun · 9:30 AM – 8:30 PM',
      verified: true,
      specialties: <ServiceCategory>[
        ServiceCategory.brakeCheck,
        ServiceCategory.oilChange,
        ServiceCategory.tyreHealth,
        ServiceCategory.general,
      ],
      priceEstimates: <PriceEstimateItem>[
        PriceEstimateItem(
          jobName: 'Engine oil + filter',
          category: ServiceCategory.oilChange,
          scooterMin: 600,
          scooterMax: 900,
          motorcycleMin: 950,
          motorcycleMax: 1500,
          includesParts: true,
        ),
        PriceEstimateItem(
          jobName: 'Brake inspection & adjustment',
          category: ServiceCategory.brakeCheck,
          scooterMin: 250,
          scooterMax: 450,
          motorcycleMin: 350,
          motorcycleMax: 650,
          includesParts: false,
        ),
        PriceEstimateItem(
          jobName: 'Tyre puncture / tube repair',
          category: ServiceCategory.tyreHealth,
          scooterMin: 150,
          scooterMax: 300,
          motorcycleMin: 180,
          motorcycleMax: 350,
          includesParts: true,
        ),
      ],
    ),
  ];
}

class GarageSeed {
  const GarageSeed({
    required this.vehicles,
    required this.reminders,
    required this.records,
    required this.settings,
  });

  final List<Vehicle> vehicles;
  final List<ServiceReminder> reminders;
  final List<ServiceRecord> records;
  final AppSettings settings;
}
