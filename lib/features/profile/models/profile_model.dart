import '../../auth/models/user_model.dart';

String? _asString(dynamic value) {
  if (value == null) return null;
  return value.toString();
}

List<String>? _asStringList(dynamic value) {
  if (value is List) {
    return value.map((e) => e.toString()).toList();
  }
  return null;
}

bool _asBool(dynamic value, {bool defaultValue = false}) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final normalized = value.toLowerCase();
    if (normalized == 'true' || normalized == '1') return true;
    if (normalized == 'false' || normalized == '0') return false;
  }
  return defaultValue;
}

/// Profile model for user profile management
class Profile {
  final int id;
  final int userId;
  final String? username;
  final String? gender;
  final dynamic phone;
  final double? weightKg;
  final double? heightCm;
  final String? dateOfBirth;
  final List<String>? healthConditions;
  final List<String>? preferredWorkoutTypes;
  final String? trainingLocation;
  final List<String>? fitnessGoals;
  final String? trainingLevel;
  final int? weeklyTrainingObjective;
  final List<String>? equipmentAvailability;
  final String? nutritionKnowledgeLevel;
  final String? preferredRecipeType;
  final bool onboardingCompleted;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? avatarUrl; // Old field for avatar URL
  final String? profileImageUrl; // New field for profile image URL

  Profile({
    required this.id,
    required this.userId,
    this.username,
    this.gender,
    this.phone,
    this.weightKg,
    this.heightCm,
    this.dateOfBirth,
    this.healthConditions,
    this.preferredWorkoutTypes,
    this.trainingLocation,
    this.fitnessGoals,
    this.trainingLevel,
    this.weeklyTrainingObjective,
    this.equipmentAvailability,
    this.nutritionKnowledgeLevel,
    this.preferredRecipeType,
    required this.onboardingCompleted,
    this.createdAt,
    this.updatedAt,
    this.avatarUrl, // Keep old field for backward compatibility
    this.profileImageUrl, // Add new field for profile image URL
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    try {
      print('do i get${json["phone"]}');

      return Profile(
        id: json['id'] as int,
        userId: int.parse(json['user_id'].toString()), // Handle string to int conversion
        username: _asString(json['username']),
        phone: json['phone'],
        gender: _asString(json['gender']),
        weightKg: _parseDouble(json['weight_kg']),
        heightCm: _parseDouble(json['height_cm']),
        dateOfBirth: _asString(json['date_of_birth']),
        healthConditions: _asStringList(json['health_conditions']),
        preferredWorkoutTypes: _asStringList(json['preferred_workout_types']),
        trainingLocation: _asString(json['training_location']),
        fitnessGoals: _asStringList(json['fitness_goals']),
        trainingLevel: _asString(json['training_level']),
        weeklyTrainingObjective: json['weekly_training_objective'] as int?,
        equipmentAvailability: _asStringList(json['equipment_availability']),
        nutritionKnowledgeLevel: _asString(json['nutrition_knowledge_level']),
        preferredRecipeType: _asString(json['preferred_recipe_type']),
        onboardingCompleted: _asBool(json['onboarding_completed']),
        createdAt: _asString(json['created_at']) != null
            ? DateTime.parse(_asString(json['created_at'])!)
            : null,
        updatedAt: _asString(json['updated_at']) != null
            ? DateTime.parse(_asString(json['updated_at'])!)
            : null,
        avatarUrl: _asString(json['avatar_url']), // Parse old avatar URL field
        profileImageUrl: _asString(json['profile_image_url']), // Parse new profile image URL field
      );
    } catch (e) {
      print('Error creating Profile from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  /// Helper method to safely parse double values from dynamic JSON data
  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    
    try {
      if (value is num) {
        return value.toDouble();
      } else if (value is String) {
        return double.parse(value);
      }
    } catch (e) {
      print('Error parsing double value: $value, error: $e');
    }
    
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'gender': gender,
      'phone': phone,
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'date_of_birth': dateOfBirth,
      'health_conditions': healthConditions,
      'preferred_workout_types': preferredWorkoutTypes,
      'training_location': trainingLocation,
      'fitness_goals': fitnessGoals,
      'training_level': trainingLevel,
      'weekly_training_objective': weeklyTrainingObjective,
      'equipment_availability': equipmentAvailability,
      'nutrition_knowledge_level': nutritionKnowledgeLevel,
      'preferred_recipe_type': preferredRecipeType,
      'onboarding_completed': onboardingCompleted,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'avatar_url': avatarUrl, // Include old avatar URL in JSON
      'profile_image_url': profileImageUrl, // Include new profile image URL in JSON
    };
  }
}

/// Profile response model that includes both user and profile data
class ProfileResponse {
  final User user;
  final Profile? profile; // Made profile nullable

  ProfileResponse({
    required this.user,
    this.profile,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    try {
      // Check if this is a direct user response (no nested user object)
      if (json.containsKey('id') && json.containsKey('name') && json.containsKey('email')) {
        // This is a direct user response, create ProfileResponse with null profile
        return ProfileResponse(
          user: User.fromJson(json),
          profile: null,
        );
      }
      
      // Handle the standard structure with nested user and profile objects
      return ProfileResponse(
        user: User.fromJson(json['user'] as Map<String, dynamic>),
        profile: json['profile'] != null 
            ? Profile.fromJson(json['profile'] as Map<String, dynamic>) 
            : null, // Handle null profile
      );
    } catch (e) {
      print('Error creating ProfileResponse from JSON: $e');
      print('JSON data: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.toJson(),
      'profile': profile?.toJson(),
    };
  }
}

/// Avatar response model for avatar upload endpoint
class AvatarResponse {
  final String avatarUrl;

  AvatarResponse({
    required this.avatarUrl,
  });

  factory AvatarResponse.fromJson(Map<String, dynamic> json) {
    return AvatarResponse(
      avatarUrl: json['avatar_url'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'avatar_url': avatarUrl,
    };
  }
}
