import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import 'json_storage_service.dart';

class ProfileService {
  // Get current user profile
  static Future<UserProfile?> getCurrentProfile() async {
    return await JsonStorageService.getProfile();
  }

  // Save profile to local storage
  static Future<UserProfile> saveProfile(UserProfile profile) async {
    return await JsonStorageService.saveProfile(profile);
  }

  // Pick and save profile image locally
  static Future<String?> pickAndUploadImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (image == null) return null;

      // Save image locally
      final localPath = await JsonStorageService.saveImageLocally(image.path);
      return localPath ?? image.path;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  // Create a default profile
  static UserProfile createDefaultProfile() {
    return UserProfile(
      id: const Uuid().v4(),
      name: '',
      studentId: '',
      section: '',
      batch: '',
      photoUrl: null,
    );
  }
}
