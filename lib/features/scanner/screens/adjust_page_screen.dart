import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/widgets/tool_state.dart';
import '../services/scan_processor.dart';
import '../widgets/corner_editor.dart';

/// Two steps: mark the page corners, then choose a filter. Returns the
/// finished page as a JPEG.
class AdjustPageScreen extends ConsumerStatefulWidget {
  const AdjustPageScreen({super.key, required this.photo});

  /// Upright JPEG.
  final Uint8List photo;

  @override
  ConsumerState<AdjustPageScreen> createState() => _AdjustPageScreenState();
}

class _AdjustPageScreenState extends ConsumerState<AdjustPageScreen>
    with ToolState {
  PageCorners _corners = PageCorners.inset;
  ScanFilter _filter = ScanFilter.enhanced;

  /// Straightened page, shown in the second step.
  Uint8List? _page;

  Future<void> _process(ScanFilter filter) => runTask('Processing', () async {
        if (!_corners.isConvex) {
          throw const AppException('Place each handle on its own page corner');
        }
        _page = await ScanProcessor.process(widget.photo, _corners, filter);
        _filter = filter;
      });

  @override
  Widget build(BuildContext context) {
    final page = _page;
    final busy = busyMessage != null;
    return PopScope(
      canPop: page == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) setState(() => _page = null);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(page == null ? 'Adjust corners' : 'Choose filter'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: busy
                ? const LinearProgressIndicator()
                : const SizedBox(height: 4),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: page == null
                      ? CornerEditor(
                          photo: widget.photo,
                          corners: _corners,
                          onChanged: (corners) =>
                              setState(() => _corners = corners),
                        )
                      : Center(
                          child: Image.memory(page, gaplessPlayback: true)),
                ),
              ),
              if (page == null)
                const Text('Drag the handles onto the page corners')
              else
                Wrap(
                  spacing: 8,
                  children: [
                    for (final filter in ScanFilter.values)
                      ChoiceChip(
                        label: Text(filter.label),
                        showCheckmark: false,
                        selected: filter == _filter,
                        onSelected: busy ? null : (_) => _process(filter),
                      ),
                  ],
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: busy
                        ? null
                        : page == null
                            ? () => _process(_filter)
                            : () => Navigator.of(context).pop(page),
                    icon: Icon(
                      page == null ? Icons.crop_rounded : Icons.check_rounded,
                    ),
                    label: Text(page == null ? 'Straighten page' : 'Add page'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
