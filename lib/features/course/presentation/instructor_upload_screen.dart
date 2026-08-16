import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/widgets/pressable_scale.dart';
import '../domain/entities/course_entity.dart';
import 'course_cubit.dart';
import 'course_state.dart';

class InstructorUploadScreen extends StatefulWidget {
  const InstructorUploadScreen({super.key});

  @override
  State<InstructorUploadScreen> createState() => _InstructorUploadScreenState();
}

class _InstructorUploadScreenState extends State<InstructorUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  String _courseName = '';
  String _instructorName = '';
  int _semesters = 1;

  final List<File> _selectedFiles = [];
  String? _selectedCourseId;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true, type: FileType.custom, allowedExtensions: ['pdf']);
    if (result != null) {
      setState(() {
        _selectedFiles.addAll(result.paths.where((p) => p != null).map((p) => File(p!)));
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final cubit = getIt<CourseCubit>();
    if (cubit.state.courses == null) {
      cubit.getAllCourses();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Content')),
      body: BlocConsumer<CourseCubit, CourseState>(
        bloc: getIt<CourseCubit>(),
        listenWhen: (previous, current) => 
            previous.actionSuccess != current.actionSuccess || 
            previous.actionError != current.actionError,
        listener: (context, state) {
          if (state.actionSuccess != null) {
            _showSuccessAnimation(context, state.actionSuccess!);
            HapticFeedback.lightImpact();
            getIt<CourseCubit>().clearActionMessages();
          } else if (state.actionError != null) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.actionError!)));
            getIt<CourseCubit>().clearActionMessages();
          }
        },
        builder: (context, state) {
          List<CourseEntity> courses = [];
          if (state.courses != null) {
            courses = state.courses!.items;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Create New Course', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Course Name', border: OutlineInputBorder()),
                    onSaved: (val) => _courseName = val ?? '',
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Instructor Name', border: OutlineInputBorder()),
                    onSaved: (val) => _instructorName = val ?? '',
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    decoration: const InputDecoration(labelText: 'Semesters', border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    onSaved: (val) => _semesters = int.tryParse(val ?? '1') ?? 1,
                  ),
                  const SizedBox(height: 16),
                  PressableScale(
                    child: ElevatedButton(
                      onPressed: state.isActionLoading ? null : () {
                        if (_formKey.currentState!.validate()) {
                          _formKey.currentState!.save();
                          getIt<CourseCubit>().createCourse(
                            courseName: _courseName,
                            instructorName: _instructorName,
                            semesters: _semesters,
                          );
                        }
                      },
                      child: state.isActionLoading ? const CircularProgressIndicator() : const Text('Create Course'),
                    ),
                  ),
                  const Divider(height: 40),
                  
                  const Text('Upload Material to Existing Course', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Select Course', border: OutlineInputBorder()),
                    value: _selectedCourseId,
                    items: courses.map((c) => DropdownMenuItem(value: c.courseId, child: Text(c.courseName))).toList(),
                    onChanged: (val) => setState(() => _selectedCourseId = val),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Pick PDF Files'),
                    onPressed: _pickFile,
                  ),
                  if (_selectedFiles.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 150),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _selectedFiles.length,
                        itemBuilder: (context, index) {
                          final file = _selectedFiles[index];
                          return ListTile(
                            dense: true,
                            leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                            title: Text(file.path.split(Platform.pathSeparator).last, maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                setState(() {
                                  _selectedFiles.removeAt(index);
                                });
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: PressableScale(
                          child: ElevatedButton(
                            onPressed: _selectedFiles.isEmpty || _selectedCourseId == null || state.isActionLoading ? null : () async {
                              for (var file in _selectedFiles) {
                                await getIt<CourseCubit>().uploadLecture(_selectedCourseId!, file);
                              }
                              setState(() {
                                _selectedFiles.clear();
                              });
                            },
                            child: const Text('Upload as Lecture(s)'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PressableScale(
                          child: ElevatedButton(
                            onPressed: _selectedFiles.isEmpty || _selectedCourseId == null || state.isActionLoading ? null : () async {
                              for (var file in _selectedFiles) {
                                await getIt<CourseCubit>().uploadPastExam(
                                  _selectedCourseId!, 
                                  file,
                                  useFallbackField: true,
                                  instName: _instructorName.isNotEmpty ? _instructorName : 'xyz',
                                );
                              }
                              setState(() {
                                _selectedFiles.clear();
                              });
                            },
                            child: const Text('Upload as Past Exam(s)'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showSuccessAnimation(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (context.mounted && Navigator.canPop(context)) Navigator.pop(context);
        });
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) {
                      return Transform.scale(
                        scale: scale,
                        child: const Icon(Icons.check_circle, color: Colors.green, size: 64),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(message, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
