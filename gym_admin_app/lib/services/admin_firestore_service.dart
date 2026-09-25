import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:gym_shared/gym_shared.dart';
import 'admin_auth_service.dart';

class AdminFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Local fallback mock store for offline/demo verification
  static final List<Exercise> _inMemoryExercises = [
    Exercise(
      id: 'ex_pushups',
      title: 'Standard Push-Up',
      description: 'A fundamental bodyweight movement for upper body pressing power.',
      steps: [
        'Start in a high plank position with hands slightly wider than shoulders.',
        'Brace core, lower chest until nearly touching floor.',
        'Press firmly through palms to return to top.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1598971639058-fab3c3109a00?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=IODxDxX7oi4',
      category: 'Chest',
      difficulty: 'Beginner',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      safetyTips: ['Do not flare elbows 90 degrees.'],
    ),
    Exercise(
      id: 'ex_bench_press',
      title: 'Barbell Flat Bench Press',
      description: 'Compound chest press for maximum upper body strength.',
      steps: [
        'Lie flat, grip bar slightly wider than shoulder width.',
        'Retract shoulder blades and lower bar to mid-chest.',
        'Press upwards explosively.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=rT7DgCr-3pg',
      category: 'Chest',
      difficulty: 'Intermediate',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      safetyTips: ['Keep wrists aligned with forearms.'],
    ),
  ];

  Stream<List<Exercise>> getExercisesStream() {
    if (!AdminAuthService.isConfigured) {
      return Stream.value(_inMemoryExercises);
    }

    return _firestore
        .collection('exercises')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Exercise.fromMap(doc.data(), id: doc.id))
          .toList();
    }).handleError((_) => _inMemoryExercises);
  }

  Stream<List<Category>> getCategoriesStream() {
    return Stream.value([
      const Category(id: 'chest', name: 'Chest', icon: 'fitness_center'),
      const Category(id: 'back', name: 'Back', icon: 'accessibility_new'),
      const Category(id: 'legs', name: 'Legs', icon: 'directions_walk'),
      const Category(id: 'arms', name: 'Arms', icon: 'sports_mma'),
      const Category(id: 'core', name: 'Core', icon: 'self_improvement'),
      const Category(id: 'cardio', name: 'Cardio', icon: 'flash_on'),
    ]);
  }

  Future<String> uploadExerciseImage(Uint8List fileBytes, String fileName) async {
    if (!AdminAuthService.isConfigured) {
      // Mock upload URL
      return 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80';
    }

    final ref = _storage.ref().child('exercise_images/$fileName');
    final uploadTask = await ref.putData(fileBytes);
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> addExercise(Exercise exercise) async {
    if (!AdminAuthService.isConfigured) {
      _inMemoryExercises.insert(0, exercise);
      return;
    }

    await _firestore.collection('exercises').add({
      ...exercise.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateExercise(Exercise exercise) async {
    if (!AdminAuthService.isConfigured) {
      final index = _inMemoryExercises.indexWhere((e) => e.id == exercise.id);
      if (index != -1) {
        _inMemoryExercises[index] = exercise;
      }
      return;
    }

    await _firestore.collection('exercises').doc(exercise.id).update(exercise.toMap());
  }

  Future<void> deleteExercise(String id) async {
    if (!AdminAuthService.isConfigured) {
      _inMemoryExercises.removeWhere((e) => e.id == id);
      return;
    }

    await _firestore.collection('exercises').doc(id).delete();
  }
}
