enum DonationStatus {
  available,
  claimed,
  completed,
}

enum DietaryType {
  veg,
  nonVeg,
  bakeryDry,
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
}

class DonationListing {
  final String id;
  final String listingCode;
  final String title;
  final String donorOrgName;
  final String donorContactPerson;
  final String donorType; // 'Hotel / Restaurant', 'Wedding Caterer', 'Bakery', 'Convention Hall'
  final String donorPhone;
  final String donorAddress;
  final String district;
  final double distanceKm; // Proximity radar: 1.8 km, 4.2 km, etc.
  final DietaryType dietaryType;
  final String foodCategory;
  final int servings;
  final String quantityDetails;
  final String prepTime;
  final String pickupDeadline;
  final String pickupInstructions;
  final bool isEvent;
  final bool digitalPactSigned;
  final String verificationPin; // 4-digit token for dual physical handoff authentication
  DonationStatus status;
  String? recipientNgoName; // Also serves as recipientName for common citizens & shelters
  String? recipientType; // 'Community Citizen', 'Family / Individual', 'Registered Shelter / Kitchen', 'Volunteer'
  String? recipientContactPerson;
  String? recipientPhone;
  String? assignedVolunteerOrDriver;
  String? ngoDarpanId; // Darpan ID or LSG Ward ID
  int countdownMinutesRemaining; // Strict 45-minute countdown after claim
  bool sensoryInspected;
  int karmaPoints; // Points awarded for salvaging/collecting this batch
  List<CoordinationStep> coordinationSteps;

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
    required this.coordinationSteps,
  });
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
}

class KarmaReward {
  final String id;
  final String title;
  final String provider;
  final String description;
  final int pointsCost;
  final String iconName;
  final String category; // 'Tax Benefit', 'Dining Discount', 'Eco Compost', 'Ward Recognition'

  KarmaReward({
    required this.id,
    required this.title,
    required this.provider,
    required this.description,
    required this.pointsCost,
    required this.iconName,
    required this.category,
  });
}
