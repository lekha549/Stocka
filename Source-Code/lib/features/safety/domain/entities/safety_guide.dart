/// Supported emergency safety guide topics.
enum SafetyGuideTopic {
  floods,
  fire,
  earthquake,
  firstAid;

  String get title => switch (this) {
        SafetyGuideTopic.floods => 'Floods',
        SafetyGuideTopic.fire => 'Fire',
        SafetyGuideTopic.earthquake => 'Earthquake',
        SafetyGuideTopic.firstAid => 'First Aid',
      };

  String get guideTitle => switch (this) {
        SafetyGuideTopic.floods => 'Flood Safety Guide',
        SafetyGuideTopic.fire => 'Fire Safety Guide',
        SafetyGuideTopic.earthquake => 'Earthquake Safety Guide',
        SafetyGuideTopic.firstAid => 'First Aid Guide',
      };
}

/// Vector illustration scene identifier shared by hero and step illustrations.
enum SafetyScene {
  floodHero,
  floodAlertKit,
  floodPowerOff,
  floodEvacuation,
  floodAvoidWater,
  safetyClearance,
  cleanup,
  fireHero,
  fireInspection,
  firePrevention,
  fireAlarm,
  fireExtinguisher,
  fireSmokeCrawl,
  fireExit,
  quakeHero,
  quakeSecureShelf,
  emergencyKit,
  quakeDropCoverHold,
  quakeAwayGlass,
  quakeOpenSpace,
  quakeAftershock,
  firstAidHero,
  firstAidSceneCheck,
  firstAidCall,
  firstAidCPR,
  firstAidAED,
  firstAidBandage,
  firstAidRecovery,
}

/// A single illustrated step in an emergency safety guide.
class SafetyGuideStep {
  const SafetyGuideStep({
    required this.phase,
    required this.title,
    required this.detail,
    required this.scene,
  });

  final String phase;
  final String title;
  final String detail;
  final SafetyScene scene;
}

/// Illustrated emergency guide with step scenes, do/avoid lists and kit items.
class SafetyGuide {
  const SafetyGuide({
    required this.topic,
    required this.heroScene,
    required this.summary,
    required this.warningBanner,
    required this.helpline,
    required this.steps,
    required this.doList,
    required this.avoidList,
    required this.kitItems,
  });

  final SafetyGuideTopic topic;
  final SafetyScene heroScene;
  final String summary;
  final String warningBanner;
  final String helpline;
  final List<SafetyGuideStep> steps;
  final List<String> doList;
  final List<String> avoidList;
  final List<String> kitItems;

  String get title => topic.title;
  String get pageTitle => topic.guideTitle;
}
