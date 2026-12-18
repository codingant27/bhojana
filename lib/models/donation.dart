enum DonationStatus {
  available,
  claimed,
  completed,
  cancelled,
}

enum DietaryType {
  veg,
  nonVeg,
  bakeryDry,
  rawProduce,
}

class CoordinationStep {
  final String title;
  final String description;
  final String timestamp;
  final bool isCompleted;
  final bool isCurrent;

  CoordinationStep({
    required this.title,
    required this.description,
    required this.timestamp,
    this.isCompleted = false,
    this.isCurrent = false,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'timestamp': timestamp,
    'isCompleted': isCompleted,
    'isCurrent': isCurrent,
  };

  factory CoordinationStep.fromJson(Map<String, dynamic> json) {
    return CoordinationStep(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      timestamp: json['timestamp'] as String? ?? '',
      isCompleted: json['isCompleted'] as bool? ?? false,
      isCurrent: json['isCurrent'] as bool? ?? false,
    );
  }
}

class DonationListing {
  final String id;
  final String listingCode;
  final String title;
  final String donorOrgName;
  final String donorContactPerson;
  final String donorType; // 'Hotel / Restaurant', 'Wedding Caterer', 'Bakery', 'Banquet Hall', 'Community Kitchen'
  final String donorPhone;
  final String donorAddress;
  final String district;
  final double distanceKm;
  final DietaryType dietaryType;
  final String foodCategory;
  final int servings;
  final String quantityDetails;
  final String prepTime;
  final String pickupDeadline;
  final String pickupInstructions;
  final bool isEvent;
  final bool digitalPactSigned;
  final String verificationPin;
  final String fssaiNumber;
  final String storageStatus; // e.g., 'Hot Insulated (>60°C)', 'Chilled (<5°C)', 'Dry Packed'
  final String vesselRequirement; // e.g., 'Bring Stainless Steel Containers'
  final String gateInstructions;
  final List<String> allergens;

  DonationStatus status;
  String? recipientNgoName;
  String? recipientType; // 'Citizen', 'Volunteer', 'Family', 'Shelter', 'Community Kitchen', 'Youth Club'
  String? recipientContactPerson;
  String? recipientPhone;
  String? assignedVolunteerOrDriver;
  String? ngoDarpanId;
  int countdownMinutesRemaining;
  bool sensoryInspected;
  int karmaPoints;
  bool incidentReported;
  String? incidentNotes;
  List<CoordinationStep> coordinationSteps;
  final String? imageUrl;

  String? get recipientName => recipientNgoName;

  DonationListing({
    required this.id,
    required this.listingCode,
    required this.title,
    required this.donorOrgName,
    required this.donorContactPerson,
    required this.donorType,
    required this.donorPhone,
    required this.donorAddress,
    required this.district,
    required this.distanceKm,
    required this.dietaryType,
    required this.foodCategory,
    required this.servings,
    required this.quantityDetails,
    required this.prepTime,
    required this.pickupDeadline,
    required this.pickupInstructions,
    this.isEvent = false,
    this.digitalPactSigned = true,
    required this.verificationPin,
    this.fssaiNumber = 'FSSAI #11321008000452 (Verified)',
    this.storageStatus = 'Hot Insulated (>60°C)',
    this.vesselRequirement = 'Bring clean stainless-steel containers / urulis',
    this.gateInstructions = 'Service Bay Rear Gate #2 - Commercial Loading Dock',
    this.allergens = const ['Zero Common Peanuts', 'Contains Milk Dairy'],
    this.status = DonationStatus.available,
    this.recipientNgoName,
    this.recipientType = 'Community Receiver',
    this.recipientContactPerson,
    this.recipientPhone,
    this.assignedVolunteerOrDriver,
    this.ngoDarpanId,
    this.countdownMinutesRemaining = 45,
    this.sensoryInspected = false,
    this.karmaPoints = 50,
    this.incidentReported = false,
    this.incidentNotes,
    this.coordinationSteps = const [],
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'listingCode': listingCode,
    'title': title,
    'donorOrgName': donorOrgName,
    'donorContactPerson': donorContactPerson,
    'donorType': donorType,
    'donorPhone': donorPhone,
    'donorAddress': donorAddress,
    'district': district,
    'distanceKm': distanceKm,
    'dietaryType': dietaryType.name,
    'foodCategory': foodCategory,
    'servings': servings,
    'quantityDetails': quantityDetails,
    'prepTime': prepTime,
    'pickupDeadline': pickupDeadline,
    'pickupInstructions': pickupInstructions,
    'isEvent': isEvent,
    'digitalPactSigned': digitalPactSigned,
    'verificationPin': verificationPin,
    'fssaiNumber': fssaiNumber,
    'storageStatus': storageStatus,
    'vesselRequirement': vesselRequirement,
    'gateInstructions': gateInstructions,
    'allergens': allergens,
    'status': status.name,
    'recipientNgoName': recipientNgoName,
    'recipientType': recipientType,
    'recipientContactPerson': recipientContactPerson,
    'recipientPhone': recipientPhone,
    'assignedVolunteerOrDriver': assignedVolunteerOrDriver,
    'ngoDarpanId': ngoDarpanId,
    'countdownMinutesRemaining': countdownMinutesRemaining,
    'sensoryInspected': sensoryInspected,
    'karmaPoints': karmaPoints,
    'incidentReported': incidentReported,
    'incidentNotes': incidentNotes,
    'imageUrl': imageUrl,
    'coordinationSteps': coordinationSteps.map((s) => s.toJson()).toList(),
  };

  factory DonationListing.fromJson(Map<String, dynamic> json) {
    DietaryType dType = DietaryType.veg;
    final dName = json['dietaryType'] as String?;
    if (dName == 'nonVeg') dType = DietaryType.nonVeg;
    if (dName == 'bakeryDry') dType = DietaryType.bakeryDry;
    if (dName == 'rawProduce') dType = DietaryType.rawProduce;

    DonationStatus dStatus = DonationStatus.available;
    final sName = json['status'] as String?;
    if (sName == 'claimed') dStatus = DonationStatus.claimed;
    if (sName == 'completed') dStatus = DonationStatus.completed;
    if (sName == 'cancelled') dStatus = DonationStatus.cancelled;

    final stepsRaw = json['coordinationSteps'] as List<dynamic>? ?? [];
    final steps = stepsRaw
        .map((e) => CoordinationStep.fromJson(e as Map<String, dynamic>))
        .toList();

    return DonationListing(
      id: json['id'] as String? ?? '0',
      listingCode: json['listingCode'] as String? ?? 'BH-0000',
      title: json['title'] as String? ?? '',
      donorOrgName: json['donorOrgName'] as String? ?? '',
      donorContactPerson: json['donorContactPerson'] as String? ?? '',
      donorType: json['donorType'] as String? ?? 'Commercial Donor',
      donorPhone: json['donorPhone'] as String? ?? '',
      donorAddress: json['donorAddress'] as String? ?? '',
      district: json['district'] as String? ?? 'Ernakulam',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 2.0,
      dietaryType: dType,
      foodCategory: json['foodCategory'] as String? ?? 'Cooked Veg',
      servings: json['servings'] as int? ?? 10,
      quantityDetails: json['quantityDetails'] as String? ?? '',
      prepTime: json['prepTime'] as String? ?? '',
      pickupDeadline: json['pickupDeadline'] as String? ?? '',
      pickupInstructions: json['pickupInstructions'] as String? ?? '',
      isEvent: json['isEvent'] as bool? ?? false,
      digitalPactSigned: json['digitalPactSigned'] as bool? ?? true,
      verificationPin: json['verificationPin'] as String? ?? '1234',
      fssaiNumber: json['fssaiNumber'] as String? ?? 'FSSAI #11321008000452 (Verified)',
      storageStatus: json['storageStatus'] as String? ?? 'Hot Insulated (>60°C)',
      vesselRequirement: json['vesselRequirement'] as String? ?? 'Bring clean stainless-steel containers / urulis',
      gateInstructions: json['gateInstructions'] as String? ?? 'Service Bay Rear Gate #2 - Commercial Loading Dock',
      allergens: (json['allergens'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          const ['Zero Common Peanuts', 'Contains Milk Dairy'],
      status: dStatus,
      recipientNgoName: json['recipientNgoName'] as String?,
      recipientType: json['recipientType'] as String? ?? 'Community Receiver',
      recipientContactPerson: json['recipientContactPerson'] as String?,
      recipientPhone: json['recipientPhone'] as String?,
      assignedVolunteerOrDriver: json['assignedVolunteerOrDriver'] as String?,
      ngoDarpanId: json['ngoDarpanId'] as String?,
      countdownMinutesRemaining: json['countdownMinutesRemaining'] as int? ?? 45,
      sensoryInspected: json['sensoryInspected'] as bool? ?? false,
      karmaPoints: json['karmaPoints'] as int? ?? 50,
      incidentReported: json['incidentReported'] as bool? ?? false,
      incidentNotes: json['incidentNotes'] as String?,
      imageUrl: json['imageUrl'] as String?,
      coordinationSteps: steps,
    );
  }

  DonationListing copyWith({
    String? id,
    String? listingCode,
    String? title,
    String? donorOrgName,
    String? donorContactPerson,
    String? donorType,
    String? donorPhone,
    String? donorAddress,
    String? district,
    double? distanceKm,
    DietaryType? dietaryType,
    String? foodCategory,
    int? servings,
    String? quantityDetails,
    String? prepTime,
    String? pickupDeadline,
    String? pickupInstructions,
    bool? isEvent,
    bool? digitalPactSigned,
    String? verificationPin,
    String? fssaiNumber,
    String? storageStatus,
    String? vesselRequirement,
    String? gateInstructions,
    List<String>? allergens,
    String? imageUrl,
    DonationStatus? status,
    String? recipientNgoName,
    String? recipientType,
    String? recipientContactPerson,
    String? recipientPhone,
    String? assignedVolunteerOrDriver,
    String? ngoDarpanId,
    int? countdownMinutesRemaining,
    bool? sensoryInspected,
    int? karmaPoints,
    bool? incidentReported,
    String? incidentNotes,
    List<CoordinationStep>? coordinationSteps,
  }) {
    return DonationListing(
      id: id ?? this.id,
      listingCode: listingCode ?? this.listingCode,
      title: title ?? this.title,
      donorOrgName: donorOrgName ?? this.donorOrgName,
      donorContactPerson: donorContactPerson ?? this.donorContactPerson,
      donorType: donorType ?? this.donorType,
      donorPhone: donorPhone ?? this.donorPhone,
      donorAddress: donorAddress ?? this.donorAddress,
      district: district ?? this.district,
      distanceKm: distanceKm ?? this.distanceKm,
      dietaryType: dietaryType ?? this.dietaryType,
      foodCategory: foodCategory ?? this.foodCategory,
      servings: servings ?? this.servings,
      quantityDetails: quantityDetails ?? this.quantityDetails,
      prepTime: prepTime ?? this.prepTime,
      pickupDeadline: pickupDeadline ?? this.pickupDeadline,
      pickupInstructions: pickupInstructions ?? this.pickupInstructions,
      isEvent: isEvent ?? this.isEvent,
      digitalPactSigned: digitalPactSigned ?? this.digitalPactSigned,
      verificationPin: verificationPin ?? this.verificationPin,
      fssaiNumber: fssaiNumber ?? this.fssaiNumber,
      storageStatus: storageStatus ?? this.storageStatus,
      vesselRequirement: vesselRequirement ?? this.vesselRequirement,
      gateInstructions: gateInstructions ?? this.gateInstructions,
      allergens: allergens ?? this.allergens,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      recipientNgoName: recipientNgoName ?? this.recipientNgoName,
      recipientType: recipientType ?? this.recipientType,
      recipientContactPerson: recipientContactPerson ?? this.recipientContactPerson,
      recipientPhone: recipientPhone ?? this.recipientPhone,
      assignedVolunteerOrDriver: assignedVolunteerOrDriver ?? this.assignedVolunteerOrDriver,
      ngoDarpanId: ngoDarpanId ?? this.ngoDarpanId,
      countdownMinutesRemaining: countdownMinutesRemaining ?? this.countdownMinutesRemaining,
      sensoryInspected: sensoryInspected ?? this.sensoryInspected,
      karmaPoints: karmaPoints ?? this.karmaPoints,
      incidentReported: incidentReported ?? this.incidentReported,
      incidentNotes: incidentNotes ?? this.incidentNotes,
      coordinationSteps: coordinationSteps ?? this.coordinationSteps,
    );
  }
}

class LeaderboardEntry {
  final int rank;
  final String name;
  final String role; // 'Donor' or 'Receiver'
  final String location;
  final int mealsSalvaged;
  final int karmaScore;
  final String badge;
  final String verifiedStatus;

  LeaderboardEntry({
    required this.rank,
    required this.name,
    required this.role,
    required this.location,
    required this.mealsSalvaged,
    required this.karmaScore,
    required this.badge,
    required this.verifiedStatus,
  });

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'name': name,
    'role': role,
    'location': location,
    'mealsSalvaged': mealsSalvaged,
    'karmaScore': karmaScore,
    'badge': badge,
    'verifiedStatus': verifiedStatus,
  };

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'] as int? ?? 1,
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? 'Donor',
      location: json['location'] as String? ?? '',
      mealsSalvaged: json['mealsSalvaged'] as int? ?? 0,
      karmaScore: json['karmaScore'] as int? ?? 0,
      badge: json['badge'] as String? ?? '',
      verifiedStatus: json['verifiedStatus'] as String? ?? '',
    );
  }
}

class KarmaReward {
  final String id;
  final String title;
  final String provider;
  final String description;
  final int pointsCost;
  final String iconName;
  final String category;

  KarmaReward({
    required this.id,
    required this.title,
    required this.provider,
    required this.description,
    required this.pointsCost,
    required this.iconName,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'provider': provider,
    'description': description,
    'pointsCost': pointsCost,
    'iconName': iconName,
    'category': category,
  };

  factory KarmaReward.fromJson(Map<String, dynamic> json) {
    return KarmaReward(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      provider: json['provider'] as String? ?? '',
      description: json['description'] as String? ?? '',
      pointsCost: json['pointsCost'] as int? ?? 100,
      iconName: json['iconName'] as String? ?? 'card_giftcard',
      category: json['category'] as String? ?? 'Voucher',
    );
  }
}
