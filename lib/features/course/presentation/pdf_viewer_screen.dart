import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../../core/dependency_injection/injection.dart';
import '../../../core/widgets/empty_state_view.dart';
import 'course_cubit.dart';

final Map<String, Uint8List> _globalPdfCache = {};

class PdfViewerScreen extends StatefulWidget {
  final String fileUrl;
  final String fileName;
  final String courseId;
  final bool isLecture;

  const PdfViewerScreen({
    super.key,
    required this.fileUrl,
    required this.fileName,
    required this.courseId,
    required this.isLecture,
  });

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final Dio _dio = Dio();
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  bool _hasError = false;
  double? _downloadProgress;

  @override
  void initState() {
    super.initState();
    _downloadPdf();
  }

  Future<void> _downloadPdf() async {
    if (_globalPdfCache.containsKey(widget.fileUrl)) {
      setState(() {
        _pdfBytes = _globalPdfCache[widget.fileUrl];
        _isLoading = false;
        _hasError = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
      _downloadProgress = null;
    });

    try {
      final response = await _dio.get<List<int>>(
        widget.fileUrl,
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          } else {
            setState(() {
              _downloadProgress = null;
            });
          }
        },
      );
      
      setState(() {
        _pdfBytes = Uint8List.fromList(response.data!);
        _globalPdfCache[widget.fileUrl] = _pdfBytes!;
        _isLoading = false;
      });
    } on DioException catch (e) {
      debugPrint('Error downloading PDF: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    } catch (e) {
      debugPrint('Unknown error downloading PDF: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  void _handleRefresh() {
    final cubit = getIt<CourseCubit>();
    if (widget.isLecture) {
      cubit.getAllLectures(widget.courseId);
    } else {
      cubit.getAllPastExams(widget.courseId);
    }
    if (context.mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_hasError) {
      return Center(
        child: EmptyStateView(
          icon: Icons.error_outline,
          title: 'Link Expired',
          description: 'This file link has expired — go back and reopen it to generate a new secure link.',
          ctaText: 'Refresh and Go Back',
          onCtaPressed: _handleRefresh,
        ),
      );
    }

    if (_isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Downloading document...', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: _downloadProgress,
                backgroundColor: Colors.grey[200],
                color: const Color(0xFF6A60A9),
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
              if (_downloadProgress != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text('${(_downloadProgress! * 100).toInt()}%', style: const TextStyle(color: Colors.grey)),
                ),
            ],
          ),
        ),
      );
    }

    if (_pdfBytes != null) {
      return SfPdfViewer.memory(
        _pdfBytes!,
        canShowScrollHead: false,
        canShowScrollStatus: false,
      );
    }

    return const SizedBox.shrink();
  }
}
