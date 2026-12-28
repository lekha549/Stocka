import '../entities/safety_guide.dart';

/// Curated illustrated emergency safety guides bundled offline.
class SafetyGuideCatalog {
  const SafetyGuideCatalog._();

  static const List<SafetyGuide> all = [
    SafetyGuide(
      topic: SafetyGuideTopic.floods,
      heroScene: SafetyScene.floodHero,
      summary:
          'Prepare before water rises, evacuate early to higher ground and keep clear of flood currents and contaminated water.',
      warningBanner:
          'Never walk, swim or drive through floodwater — 15 cm of moving water can knock an adult down.',
      helpline: 'Emergency Helpline: 112 · Local Flood Control Room',
      steps: [
        SafetyGuideStep(
          phase: 'Before',
          title: 'Monitor alerts and pack essentials',
          detail:
              'Follow official weather and flood warnings. Pack documents, medicines and water in waterproof pouches.',
          scene: SafetyScene.floodAlertKit,
        ),
        SafetyGuideStep(
          phase: 'Before',
          title: 'Raise stock and switch off power',
          detail:
              'Move electronics and stock to upper shelves and turn off the main power supply before water enters.',
          scene: SafetyScene.floodPowerOff,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Evacuate to higher ground',
          detail:
              'Leave low-lying zones immediately via marked routes. Never use flooded underpasses or basements.',
          scene: SafetyScene.floodEvacuation,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Avoid walking or driving in water',
          detail:
              'Turn around at waterlogged roads and do not wade near drains, culverts or moving currents.',
          scene: SafetyScene.floodAvoidWater,
        ),
        SafetyGuideStep(
          phase: 'After',
          title: 'Return only after official clearance',
          detail:
              'Wait for authorities to declare buildings safe and inspect walls, floors and wiring from outside first.',
          scene: SafetyScene.safetyClearance,
        ),
        SafetyGuideStep(
          phase: 'After',
          title: 'Clean, dry and disinfect safely',
          detail:
              'Wear gloves and boots, discard contaminated food or soaked stock and disinfect floors and shelves.',
          scene: SafetyScene.cleanup,
        ),
      ],
      doList: [
        'Keep a charged power bank and battery radio ready',
        'Store emergency stock at least 30 cm above floor level',
        'Follow official evacuation orders immediately',
        'Drink sealed bottled or boiled water only',
      ],
      avoidList: [
        'Do not touch fallen power lines or wet switchboards',
        'Never drive around barricades on flooded roads',
        'Avoid food that came in contact with floodwater',
        'Do not shelter inside vehicles in flash-flood zones',
      ],
      kitItems: [
        'Bottled water and ready-to-eat food for 3 days',
        'Flashlight with spare batteries and power bank',
        'First aid kit and essential prescription medicines',
        'Waterproof document pouch and whistle',
        'Rubber boots, gloves and battery-powered radio',
      ],
    ),
    SafetyGuide(
      topic: SafetyGuideTopic.fire,
      heroScene: SafetyScene.fireHero,
      summary:
          'Prevent fire hazards, raise the alarm early, tackle only small fires if trained, and evacuate low under smoke.',
      warningBanner:
          'Never use elevators during a fire and never re-enter a burning building for belongings.',
      helpline: 'Fire & Rescue: 101 · Emergency: 112',
      steps: [
        SafetyGuideStep(
          phase: 'Before',
          title: 'Inspect extinguishers and exits',
          detail:
              'Check pressure gauges monthly, keep corridors and emergency exits clear and test alarms regularly.',
          scene: SafetyScene.fireInspection,
        ),
        SafetyGuideStep(
          phase: 'Before',
          title: 'Control heat, fuel and electrical loads',
          detail:
              'Avoid overloaded power strips and store flammable liquids away from ignition sources in cabinets.',
          scene: SafetyScene.firePrevention,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Raise the alarm and call 101',
          detail:
              'Shout Fire, press the manual call point and call 101 with the exact building address and floor.',
          scene: SafetyScene.fireAlarm,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Use PASS only on small fires',
          detail:
              'Pull the pin, Aim at the base, Squeeze the handle and Sweep side to side — keep an exit behind you.',
          scene: SafetyScene.fireExtinguisher,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Crawl low and close doors',
          detail:
              'Stay below smoke, use stairs instead of lifts, close doors behind you and go to the assembly point.',
          scene: SafetyScene.fireSmokeCrawl,
        ),
        SafetyGuideStep(
          phase: 'After',
          title: 'Account for everyone at assembly',
          detail:
              'Gather at the muster point, inform fire crews of anyone missing and wait for all-clear before returning.',
          scene: SafetyScene.fireExit,
        ),
      ],
      doList: [
        'Test smoke detectors and alarms every month',
        'Keep a clear path to exits and extinguishers',
        'Feel doors with the back of your hand before opening',
        'Call 101 once you are safely outside',
      ],
      avoidList: [
        'Never pour water on electrical or oil fires',
        'Do not hide in restrooms or under tables during fire',
        'Never prop open fire doors or block corridors',
        'Do not go back inside for phones or stock cartons',
      ],
      kitItems: [
        'Class ABC fire extinguisher within 15 m reach',
        'Smoke alarms and manual call points tested',
        'Flashlight for smoky stairwells',
        'Emergency exit plan posted near doors',
        'First aid burn dressings (non-adhesive)',
      ],
    ),
    SafetyGuide(
      topic: SafetyGuideTopic.earthquake,
      heroScene: SafetyScene.quakeHero,
      summary:
          'Drop, cover and hold on while shaking lasts, stay away from glass and shelves, and prepare for aftershocks.',
      warningBanner:
          'Do not run outside, use stairs or take elevators while the ground is shaking.',
      helpline: 'Emergency Helpline: 112 · Disaster Control Room',
      steps: [
        SafetyGuideStep(
          phase: 'Before',
          title: 'Anchor shelves and heavy stock',
          detail:
              'Bolt tall racks to structural walls and store heavy cartons and chemicals on bottom shelves.',
          scene: SafetyScene.quakeSecureShelf,
        ),
        SafetyGuideStep(
          phase: 'Before',
          title: 'Keep emergency supplies accessible',
          detail:
              'Stash flashlights, whistles, sturdy shoes and a first aid kit where nothing heavy can fall on them.',
          scene: SafetyScene.emergencyKit,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Drop, cover and hold on',
          detail:
              'Drop to hands and knees, shelter head and neck under a sturdy table and hold on until shaking stops.',
          scene: SafetyScene.quakeDropCoverHold,
        ),
        SafetyGuideStep(
          phase: 'During',
          title: 'Stay away from glass and racks',
          detail:
              'Move away from windows, mirrors and tall shelving. If in bed, stay in bed and cover your head.',
          scene: SafetyScene.quakeAwayGlass,
        ),
        SafetyGuideStep(
          phase: 'After',
          title: 'Move to an open safe area',
          detail:
              'Once shaking stops, check for injuries, leave by stairs calmly and gather in an open space.',
          scene: SafetyScene.quakeOpenSpace,
        ),
        SafetyGuideStep(
          phase: 'After',
          title: 'Watch for aftershocks and leaks',
          detail:
              'Turn off gas or electricity if damaged, avoid cracked buildings and drop-cover-hold on aftershocks.',
          scene: SafetyScene.quakeAftershock,
        ),
      ],
      doList: [
        'Protect your head and neck with your arms',
        'Hold on to your shelter until shaking stops',
        'Check your surroundings for fallen debris',
        'Use text messages to communicate after a quake',
      ],
      avoidList: [
        'Do not stand under doorways in modern buildings',
        'Never light matches if you smell gas',
        'Do not use elevators after an earthquake',
        'Stay away from coastal areas after strong shaking',
      ],
      kitItems: [
        'Whistle to signal for help if trapped',
        'Flashlight and extra batteries near every room',
        'Sturdy closed-toe shoes kept by beds',
        'First aid kit with gauze and antiseptic',
        'Water, snacks and dust masks',
      ],
    ),
    SafetyGuide(
      topic: SafetyGuideTopic.firstAid,
      heroScene: SafetyScene.firstAidHero,
      summary:
          'Check scene safety, call for medical help early, and give basic life-saving care for CPR, bleeding and recovery.',
      warningBanner:
          'Your safety comes first — never enter an unsafe area or move an injured person unless danger is immediate.',
      helpline: 'Ambulance: 108 · Emergency: 112',
      steps: [
        SafetyGuideStep(
          phase: 'Assess',
          title: 'Check scene safety and response',
          detail:
              'Look for wires, traffic or chemical hazards, then gently tap the person and ask loudly if they are okay.',
          scene: SafetyScene.firstAidSceneCheck,
        ),
        SafetyGuideStep(
          phase: 'Call',
          title: 'Call 108 or 112 on speakerphone',
          detail:
              'Give your exact location, callback number, number of casualties and the condition of the person.',
          scene: SafetyScene.firstAidCall,
        ),
        SafetyGuideStep(
          phase: 'CPR',
          title: 'Give chest compressions if not breathing',
          detail:
              'Push hard and fast in the center of the chest at 100–120 compressions per minute and depth about 5 cm.',
          scene: SafetyScene.firstAidCPR,
        ),
        SafetyGuideStep(
          phase: 'CPR',
          title: 'Attach an AED if available',
          detail:
              'Switch on the defibrillator, place pads as pictured on them and follow the spoken instructions.',
          scene: SafetyScene.firstAidAED,
        ),
        SafetyGuideStep(
          phase: 'Wounds',
          title: 'Apply direct pressure to stop bleeding',
          detail:
              'Press firmly with a clean cloth or sterile pad and add more layers on top without lifting soaked ones.',
          scene: SafetyScene.firstAidBandage,
        ),
        SafetyGuideStep(
          phase: 'Recovery',
          title: 'Use recovery position and monitor',
          detail:
              'If breathing but unresponsive, roll onto their side, tilt head slightly back and check breathing.',
          scene: SafetyScene.firstAidRecovery,
        ),
      ],
      doList: [
        'Wear disposable gloves if they are available',
        'Keep the casualty warm and reassure them calmly',
        'Note the time any symptoms started',
        'Stay with the person until medics arrive',
      ],
      avoidList: [
        'Never give food or drink to an unconscious person',
        'Do not apply ice or ointments on severe burns',
        'Do not move a person with a suspected neck injury',
        'Never remove an embedded object from a wound',
      ],
      kitItems: [
        'Sterile gauze pads and roller bandages',
        'Antiseptic wipes and adhesive tape',
        'Disposable gloves and CPR pocket mask',
        'Triangular bandages and blunt-tip scissors',
        'Instant cold packs and emergency blanket',
      ],
    ),
  ];

  static SafetyGuide byTopic(SafetyGuideTopic topic) {
    return all.firstWhere((g) => g.topic == topic);
  }
}
