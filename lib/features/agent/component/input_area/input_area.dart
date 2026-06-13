import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/features/agent/component/input_area/sheet_agent_input_config.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/features/agent/component/input_area/input_area_image_preview.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/features/agent/component/input_area/image/page_image_preview.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/state_search_suggestion.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/shared/image/image_picker_operations.dart';

class InputArea extends ConsumerStatefulWidget {
  const InputArea({
    super.key,
    required this.onSend,
    this.onFocus,
    this.onUnfocus,
    this.initialImages,
    this.autofocus = false,
    this.onInputAreaHeightChanged,
  });

  final Future<void> Function(String text, List<MultiImageFile> images) onSend;
  final VoidCallback? onFocus;
  final VoidCallback? onUnfocus;
  final List<MultiImageFile>? initialImages;
  final bool autofocus;
  final ValueChanged<double>? onInputAreaHeightChanged;

  @override
  ConsumerState<InputArea> createState() => _InputAreaState();
}

class _InputAreaState extends ConsumerState<InputArea> {
  // --- controller & focus ---
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  // the key for measuring the height of the container
  final GlobalKey _containerKey = GlobalKey();

  // --- input state ---
  List<MultiImageFile> _imageFiles = [];
  bool _isGenerating = false;
  // the height of the container before the last notification
  double _lastHeight = 0;

  // ------------------------------ Lifecycle ------------------------------
  @override
  void initState() {
    super.initState();
    // ビルド中は provider を更新できないため、1フレーム後にリセット
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(inputTextForSuggestionProvider.notifier).state = '';
      }
    });
    _focusNode.addListener(_handleFocusChange);
    _controller.addListener(_reportSizeAfterFrame);
    _controller.addListener(_syncInputToSuggestion);
    if (widget.initialImages != null) {
      _imageFiles = List.from(widget.initialImages!);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSize());
  }

  void _syncInputToSuggestion() {
    if (!mounted) return;
    ref.read(inputTextForSuggestionProvider.notifier).state =
        _controller.text;
  }

   @override
  void didUpdateWidget(InputArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialImages != oldWidget.initialImages) {
      setState(() {
        _imageFiles = List.from(widget.initialImages ?? []);
      });
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _controller.removeListener(_reportSizeAfterFrame);
    _controller.removeListener(_syncInputToSuggestion);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // ------------------------------ Size measurement ------------------------------
  /// report the size after the layout is determined (the next frame)
  /// to respond to the height change of the TextField
  void _reportSizeAfterFrame() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSize());
  }

  /// get the current height from the actual RenderBox and execute the callback if there is a change
  void _reportSize() {
    if (!mounted) return;
    final RenderBox? renderBox =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final height = renderBox.size.height;
      if (height != _lastHeight) {
        _lastHeight = height;
        widget.onInputAreaHeightChanged?.call(height);
      }
    }
  }

   // ------------------------------ focus & action ------------------------------
  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      widget.onFocus?.call();
    }
  }

  IconData _actionIcon(bool hasText, bool hasImages) {
    if (_isGenerating) return Symbols.square_rounded;
    if (hasText || hasImages) return Symbols.send_rounded;
    return Symbols.photo_camera_rounded;
  }

  Future<void> _handleActionPressed(
      BuildContext context, bool hasText, bool hasImages) async {
    if (hasText || hasImages) {
      if (_isGenerating) return;
      _sendMessage();
    } else if (!_isGenerating) {
      _pickImage();
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text;
    final images = List<MultiImageFile>.from(_imageFiles);
    _controller.clear();
    setState(() {
      _imageFiles.clear();
      _isGenerating = true;
    });
    widget.onUnfocus?.call();

    try {
      await widget.onSend(text, images);
    } finally {
      if (mounted) {
        setState(() => _isGenerating = false);
      }
    }
  }

  // ------------------------------ image operations ------------------------------
  Future<void> _pickImage() async {
    await pickImageFromCamera(context, onPicked: (file) {
      setState(() => _imageFiles.add(file));
    });
    _requestFocus();
  }

  Future<void> _pickGallery() async {
    await pickImageFromGallery(onPicked: (files) {
      setState(() => _imageFiles.addAll(files));
    });
    _requestFocus();
  }

  void _requestFocus() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
    });
  }

  void _handleImageTap(int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PageImagePreview(
          imageFiles: _imageFiles,
          onDescriptionsChanged: (i, description) {
            setState(() {
              _imageFiles[i] =
                  _imageFiles[i].copyWith(description: description);
            });
          },
        ),
      ),
    );
  }

  // ---------------------------------- build ------------------------------------
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _reportSize());
    final l10n = AppLocalizations.of(context)!;

    return Container(
      key: _containerKey,
      constraints: const BoxConstraints(maxHeight: 460),
      padding: const EdgeInsets.fromLTRB(8.0, 4.0, 4.0, 4.0),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white,
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.op10,
            offset: const Offset(0, 10),
            blurRadius: 24,
          ),
          BoxShadow(
            color: Colors.black.op04, // 広がる薄い影
            offset: const Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InputAreaImagePreview(
            imageFiles: _imageFiles,
            onRemoved: (index) {
              setState(() {
                _imageFiles.removeAt(index);
              });
            },
            onTap: _handleImageTap,
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, child) {
              final hasText = value.text.isNotEmpty;
              final hasImages = _imageFiles.isNotEmpty;
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: () {
                      widget.onUnfocus?.call();
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        useRootNavigator: true,
                        builder: (context) {
                          return SheetAgentInputConfig(
                            onCameraTap: () {
                              Navigator.pop(context);
                              _pickImage();
                            },
                            onGalleryTap: () {
                              Navigator.pop(context);
                              _pickGallery();
                            },
                          );
                        },
                      );
                    },
                    style: IconButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: const CircleBorder(),
                      fixedSize: const Size(42, 42),
                      alignment: Alignment.center,
                    ),
                    icon: const Icon(
                      Symbols.add_rounded,
                      fill: 1,
                      weight: 400,
                      opticalSize: 28,
                      size: 32,
                      color: gray,
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(4.0),
                      constraints: const BoxConstraints(
                        minHeight: 46,
                        maxHeight: 300,
                      ),
                      child: TextField(
                        focusNode: _focusNode,
                        controller: _controller,
                        autofocus: widget.autofocus,
                        maxLines: null,
                        keyboardType: TextInputType.multiline,
                        decoration: InputDecoration(
                          hintText: l10n.home_searchPlaceholder,
                          hintStyle: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: gray,
                                fontWeight: FontWeight.w500,
                                ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: black),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () =>
                        _handleActionPressed(context, hasText, hasImages),
                    style: IconButton.styleFrom(
                      backgroundColor: brandPrimary,
                      padding: EdgeInsets.zero,
                      alignment: Alignment.center,
                      shape: const CircleBorder(),
                      fixedSize: const Size(42, 42),
                    ),
                    icon: Icon(
                      _actionIcon(hasText, hasImages),
                      fill: 1,
                      weight: 400,
                      opticalSize: 24,
                      size: _isGenerating ? 20 : 26,
                      color: white,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
