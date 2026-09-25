import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:gym_shared/gym_shared.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/admin_providers.dart';

class AdminAddEditExerciseScreen extends ConsumerStatefulWidget {
  final Exercise? initialExercise;

  const AdminAddEditExerciseScreen({
    super.key,
    this.initialExercise,
  });

  @override
  ConsumerState<AdminAddEditExerciseScreen> createState() =>
      _AdminAddEditExerciseScreenState();
}

class _AdminAddEditExerciseScreenState
    extends ConsumerState<AdminAddEditExerciseScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _videoUrlController;
  late TextEditingController _imageUrlController;

  late List<TextEditingController> _stepControllers;
  String _selectedCategory = 'Chest';
  String _selectedDifficulty = 'Beginner';
  bool _isSaving = false;
  Uint8List? _pickedImageBytes;

  @override
  void initState() {
    super.initState();
    final ex = widget.initialExercise;
    _titleController = TextEditingController(text: ex?.title ?? '');
    _descriptionController = TextEditingController(text: ex?.description ?? '');
    _videoUrlController = TextEditingController(text: ex?.videoUrl ?? '');
    _imageUrlController = TextEditingController(text: ex?.imageUrl ?? '');

    if (ex != null && ex.steps.isNotEmpty) {
      _stepControllers =
          ex.steps.map((s) => TextEditingController(text: s)).toList();
    } else {
      _stepControllers = [
        TextEditingController(),
        TextEditingController(),
      ];
    }

    if (ex != null) {
      _selectedCategory = ex.category;
      _selectedDifficulty = ex.difficulty;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _videoUrlController.dispose();
    _imageUrlController.dispose();
    for (var c in _stepControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addStep() {
    setState(() {
      _stepControllers.add(TextEditingController());
    });
  }

  void _removeStep(int index) {
    if (_stepControllers.length > 1) {
      setState(() {
        _stepControllers[index].dispose();
        _stepControllers.removeAt(index);
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final bytes = await image.readAsBytes();
      setState(() {
        _pickedImageBytes = bytes;
      });
    }
  }

  Exercise _buildExerciseFromForm() {
    final steps = _stepControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    return Exercise(
      id: widget.initialExercise?.id ?? 'ex_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      steps: steps,
      imageUrl: _imageUrlController.text.trim().isNotEmpty
          ? _imageUrlController.text.trim()
          : (widget.initialExercise?.imageUrl ?? 'https://images.unsplash.com/photo-1517838277536-f5f99be501cd?auto=format&fit=crop&w=800&q=80'),
      videoUrl: _videoUrlController.text.trim().isNotEmpty
          ? _videoUrlController.text.trim()
          : null,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      createdAt: widget.initialExercise?.createdAt ?? DateTime.now(),
      safetyTips: widget.initialExercise?.safetyTips ?? [],
    );
  }

  void _previewExercise() {
    final exercise = _buildExerciseFromForm();
    context.push('/admin/exercise/preview', extra: exercise);
  }

  Future<void> _saveExercise() async {
    if (!_formKey.currentState!.validate()) return;

    final steps = _stepControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (steps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one step for the exercise.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final firestoreService = ref.read(adminFirestoreServiceProvider);
      String finalImageUrl = _imageUrlController.text.trim();

      if (_pickedImageBytes != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        finalImageUrl = await firestoreService.uploadExerciseImage(
          _pickedImageBytes!,
          fileName,
        );
      } else if (finalImageUrl.isEmpty && widget.initialExercise != null) {
        finalImageUrl = widget.initialExercise!.imageUrl;
      }

      final exercise = Exercise(
        id: widget.initialExercise?.id ?? '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        steps: steps,
        imageUrl: finalImageUrl,
        videoUrl: _videoUrlController.text.trim().isNotEmpty
            ? _videoUrlController.text.trim()
            : null,
        category: _selectedCategory,
        difficulty: _selectedDifficulty,
        createdAt: widget.initialExercise?.createdAt ?? DateTime.now(),
        safetyTips: widget.initialExercise?.safetyTips ?? [],
      );

      if (widget.initialExercise == null) {
        await firestoreService.addExercise(exercise);
      } else {
        await firestoreService.updateExercise(exercise);
      }

      ref.invalidate(adminExercisesStreamProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Exercise saved successfully!'),
            backgroundColor: AppColors.neonLime,
            contentTextStyle: TextStyle(
              color: AppColors.onNeonLime,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving exercise: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialExercise != null;
    final categoriesAsync = ref.watch(adminCategoriesStreamProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: Text(isEditing ? 'Edit Exercise' : 'Add Exercise'),
        actions: [
          IconButton(
            icon: const Icon(Icons.visibility_outlined, color: AppColors.neonLime),
            tooltip: 'Preview',
            onPressed: _previewExercise,
          ),
          IconButton(
            icon: const Icon(Icons.check_rounded, color: AppColors.neonLime),
            tooltip: 'Save',
            onPressed: _isSaving ? null : _saveExercise,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image Upload Tile
                      _buildImageUploadTile(),
                      const SizedBox(height: 20),

                      // Title field
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          hintText: 'e.g. Barbell Bench Press',
                        ),
                        validator: (val) =>
                            (val == null || val.trim().isEmpty) ? 'Enter exercise title' : null,
                      ),
                      const SizedBox(height: 16),

                      // Multi-line Description
                      TextFormField(
                        controller: _descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          hintText: 'Brief explanation of muscle activation & target area...',
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Video URL (Optional)
                      TextFormField(
                        controller: _videoUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Video URL (Optional)',
                          hintText: 'https://www.youtube.com/watch?v=...',
                          prefixIcon: Icon(Icons.video_collection_outlined),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Category Dropdown
                      const Text(
                        'Category',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      categoriesAsync.maybeWhen(
                        data: (categories) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: categories.any((c) => c.name == _selectedCategory)
                                  ? _selectedCategory
                                  : (categories.isNotEmpty ? categories.first.name : null),
                              dropdownColor: AppColors.surface,
                              isExpanded: true,
                              icon: const Icon(Icons.arrow_drop_down, color: AppColors.neonLime),
                              items: categories
                                  .map((c) => DropdownMenuItem(
                                        value: c.name,
                                        child: Text(c.name),
                                      ))
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedCategory = val);
                                }
                              },
                            ),
                          ),
                        ),
                        orElse: () => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 24),

                      // Difficulty Segmented Button
                      const Text(
                        'Difficulty Level',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'Beginner', label: Text('Beginner')),
                            ButtonSegment(value: 'Intermediate', label: Text('Intermediate')),
                            ButtonSegment(value: 'Advanced', label: Text('Advanced')),
                          ],
                          selected: {_selectedDifficulty},
                          onSelectionChanged: (newSelection) {
                            setState(() {
                              _selectedDifficulty = newSelection.first;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Dynamic Numbered Steps Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Step-by-Step Instructions',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _addStep,
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('+ Add Step'),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      ...List.generate(_stepControllers.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 32,
                                height: 48,
                                alignment: Alignment.center,
                                child: Container(
                                  width: 26,
                                  height: 26,
                                  alignment: Alignment.center,
                                  decoration: const BoxDecoration(
                                    color: AppColors.neonLime,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: AppColors.onNeonLime,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  controller: _stepControllers[index],
                                  maxLines: 2,
                                  decoration: InputDecoration(
                                    hintText: 'Describe step ${index + 1}...',
                                    contentPadding:
                                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  ),
                                ),
                              ),
                              if (_stepControllers.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                                  onPressed: () => _removeStep(index),
                                ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),

            // Fixed Bottom Neon Lime Full-Width Button "Save Exercise"
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveExercise,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.neonLime,
                    foregroundColor: AppColors.onNeonLime,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: AppColors.onNeonLime,
                          ),
                        )
                      : Text(
                          isEditing ? 'Save Changes' : 'Save Exercise',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageUploadTile() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 160,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.neonLime.withOpacity(0.5),
            width: 1.5,
            style: BorderStyle.solid,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: _pickedImageBytes != null
            ? Image.memory(_pickedImageBytes!, fit: BoxFit.cover)
            : (widget.initialExercise?.imageUrl.isNotEmpty == true)
                ? Image.network(
                    widget.initialExercise!.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildImagePlaceholder(),
                  )
                : _buildImagePlaceholder(),
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.cloud_upload_outlined, color: AppColors.neonLime, size: 36),
          SizedBox(height: 8),
          Text(
            'Tap to upload exercise image (Required)',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'PNG, JPG up to 5MB',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
