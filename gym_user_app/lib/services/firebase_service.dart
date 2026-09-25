import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gym_shared/gym_shared.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static bool _isFirebaseInitialized = false;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _isFirebaseInitialized = true;
    } catch (_) {
      // Firebase not configured yet via FlutterFire CLI or running in mock preview mode
      _isFirebaseInitialized = false;
    }
  }

  static bool get isConfigured => _isFirebaseInitialized;

  // Stream of all exercises from Firestore with mock fallback
  Stream<List<Exercise>> getExercisesStream() {
    if (!_isFirebaseInitialized) {
      return Stream.value(_sampleExercises);
    }

    try {
      return _firestore
          .collection('exercises')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) {
        if (snapshot.docs.isEmpty) {
          return _sampleExercises;
        }
        return snapshot.docs
            .map((doc) => Exercise.fromMap(doc.data(), id: doc.id))
            .toList();
      }).handleError((_) {
        return _sampleExercises;
      });
    } catch (_) {
      return Stream.value(_sampleExercises);
    }
  }

  // Stream of categories
  Stream<List<Category>> getCategoriesStream() {
    if (!_isFirebaseInitialized) {
      return Stream.value(_sampleCategories);
    }

    try {
      return _firestore.collection('categories').snapshots().map((snapshot) {
        if (snapshot.docs.isEmpty) {
          return _sampleCategories;
        }
        return snapshot.docs
            .map((doc) => Category.fromMap(doc.data(), id: doc.id))
            .toList();
      }).handleError((_) {
        return _sampleCategories;
      });
    } catch (_) {
      return Stream.value(_sampleCategories);
    }
  }

  // Fallback initial categories matching the prompt (Chest, Back, Legs, Arms, Core, Cardio)
  static final List<Category> _sampleCategories = [
    const Category(id: 'chest', name: 'Chest', icon: 'fitness_center'),
    const Category(id: 'back', name: 'Back', icon: 'accessibility_new'),
    const Category(id: 'legs', name: 'Legs', icon: 'directions_walk'),
    const Category(id: 'arms', name: 'Arms', icon: 'sports_mma'),
    const Category(id: 'core', name: 'Core', icon: 'self_improvement'),
    const Category(id: 'cardio', name: 'Cardio', icon: 'flash_on'),
  ];

  // Fallback initial exercises with steps, safety tips, and free YouTube video tutorials
  static final List<Exercise> _sampleExercises = [
    Exercise(
      id: 'ex_pushups',
      title: 'Standard Push-Up',
      description: 'A fundamental bodyweight movement for upper body pressing power, targeting chest, triceps, and anterior deltoids.',
      steps: [
        'Start in a high plank position with your hands slightly wider than shoulder-width.',
        'Brace your core, squeeze your glutes, and maintain a straight line from heels to crown.',
        'Lower your body by bending elbows at a 45-degree angle until your chest nearly grazes the floor.',
        'Press firmly through your palms to return to the locked-out starting position.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1598971639058-fab3c3109a00?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=IODxDxX7oi4',
      category: 'Chest',
      difficulty: 'Beginner',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
      safetyTips: [
        'Avoid flaring your elbows straight out to 90 degrees to protect your shoulder joint.',
        'Do not let your lower back sag; keep glutes and abs actively engaged.',
      ],
    ),
    Exercise(
      id: 'ex_bench_press',
      title: 'Barbell Flat Bench Press',
      description: 'The king of chest exercises for developing raw strength, pectoral mass, and tricep extension strength.',
      steps: [
        'Lie flat on the bench with eyes directly under the racked bar.',
        'Grip the bar slightly wider than shoulder-width, plant both feet flat on the floor.',
        'Retract your scapulae (pull shoulder blades together) and unrack the weight over your sternum.',
        'Lower the bar with control to your lower-chest/sternum level, keeping elbows tucked ~45-75 degrees.',
        'Drive through your heels and press the bar upwards in a subtle J-curve back to the start.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=rT7DgCr-3pg',
      category: 'Chest',
      difficulty: 'Intermediate',
      createdAt: DateTime.now().subtract(const Duration(days: 4)),
      safetyTips: [
        'Never use a "thumbless" or suicide grip when benching.',
        'Keep wrists stacked vertically above elbows to avoid wrist strain.',
      ],
    ),
    Exercise(
      id: 'ex_bodyweight_squat',
      title: 'Bodyweight Air Squat',
      description: 'Foundational lower body compound movement recruiting quadriceps, hamstrings, and gluteal muscles.',
      steps: [
        'Stand with feet shoulder-width apart, toes pointing slightly outward (about 15 degrees).',
        'Initiate the descent by breaking at hips and knees simultaneously.',
        'Keep your chest high, spine neutral, and knees tracking in line with your toes.',
        'Descend until hip crease is parallel with or below the top of the knees.',
        'Drive through midfoot and heels to stand back up, locking out hips at the top.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1574680096145-d05b474e2155?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=aclHkVaku9U',
      category: 'Legs',
      difficulty: 'Beginner',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      safetyTips: [
        'Do not let knees cave inward (valgus collapse) during the ascent.',
        'Keep heels planted flat on the floor the entire time.',
      ],
    ),
    Exercise(
      id: 'ex_dumbbell_row',
      title: 'Single-Arm Dumbbell Row',
      description: 'Unilateral compound pull that builds thickness across the latissimus dorsi, rhomboids, and rear delts.',
      steps: [
        'Place one knee and same-side hand firmly on a flat bench for torso support.',
        'With your free hand, grip a dumbbell, letting it hang directly under your shoulder.',
        'Pull your elbow straight back toward your hip, keeping elbow close to your ribcage.',
        'Squeeze your back muscles at the top contraction for one second.',
        'Lower the dumbbell under control with a full stretch at the bottom.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1534438327276-14e5300c3a48?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=pYcpY20QaE8',
      category: 'Back',
      difficulty: 'Beginner',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
      safetyTips: [
        'Avoid twisting your torso to yank the weight up.',
        'Maintain a neutral neck alignment; gaze down and slightly forward.',
      ],
    ),
    Exercise(
      id: 'ex_plank',
      title: 'Forearm Core Plank',
      description: 'Isometric core stability hold creating anti-extension strength and pelvic control.',
      steps: [
        'Lie face down, resting on your forearms with elbows directly under shoulders.',
        'Tuck your toes and elevate your hips until your body forms a straight board.',
        'Draw your navel toward your spine, squeeze glutes, and press forearms into the floor.',
        'Breathe steadily while holding position for the prescribed duration (30-60s).',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1566241142559-40e1dab266c6?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=pvIjsG5Svck',
      category: 'Core',
      difficulty: 'Beginner',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      safetyTips: [
        'Do not allow lower back to hyperextend or sag toward the floor.',
        'Keep shoulder blades separated, avoiding collapsing between shoulders.',
      ],
    ),
    Exercise(
      id: 'ex_pullups',
      title: 'Strict Overhand Pull-Up',
      description: 'The gold standard bodyweight vertical pulling movement for upper back width and forearm strength.',
      steps: [
        'Grip an overhead bar with palms facing away (pronated) slightly wider than shoulders.',
        'Hang freely with straight arms in a dead hang, engage shoulders downward.',
        'Drive elbows down towards hips while pulling chest toward the bar.',
        'Clear your chin cleanly over the bar at the peak of the movement.',
        'Lower under complete control back to a full dead hang.',
      ],
      imageUrl: 'https://images.unsplash.com/photo-1526506118085-60ce8714f8c5?auto=format&fit=crop&w=800&q=80',
      videoUrl: 'https://www.youtube.com/watch?v=eGo4IYlbE5g',
      category: 'Back',
      difficulty: 'Intermediate',
      createdAt: DateTime.now().subtract(const Duration(days: 6)),
      safetyTips: [
        'Avoid kicking your legs or kipping to generate momentum.',
        'Control the descent to protect the bicep tendons.',
      ],
    ),
  ];
}
