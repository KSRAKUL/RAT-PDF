import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/file_record.dart';
import '../errors/app_exception.dart';
import '../utils/file_picking.dart';

/// Progress and error handling shared by all tool screens.
mixin ToolState<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Shown over the screen while a task runs; null when idle.
  String? busyMessage;

  /// From 0 to 1, or null when the duration is unknown.
  double? progress;

  /// Files produced by the last successful task.
  List<FileRecord> results = const [];

  /// Runs [action] behind the progress overlay and reports failures.
  Future<void> runTask(String message, Future<void> Function() action) async {
    if (busyMessage != null) return;
    setState(() {
      busyMessage = message;
      progress = null;
      results = const [];
    });
    try {
      await action();
    } on AppException catch (e) {
      showMessage(e.message);
    } catch (e, stack) {
      debugPrint('Task failed: $e\n$stack');
      showMessage('Something went wrong. The original file was not changed.');
    } finally {
      if (mounted) setState(() => busyMessage = null);
    }
  }

  void reportProgress(double value) {
    if (mounted) setState(() => progress = value.clamp(0, 1));
  }

  /// Lets the user pick files, reporting any problem.
  Future<List<PickedDocument>> pick(
    FileKind kind, {
    bool multiple = false,
  }) async {
    try {
      return await pickDocuments(kind, multiple: multiple);
    } on AppException catch (e) {
      showMessage(e.message);
    } catch (e) {
      debugPrint('File picker failed: $e');
      showMessage('The file could not be opened');
    }
    return const [];
  }

  void showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
