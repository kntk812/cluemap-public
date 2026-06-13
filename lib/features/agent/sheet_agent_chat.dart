import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/features/agent/component/chat_agent_content/agent_chat_list.dart';
import 'package:cluemap/features/agent/component/input_area/input_area.dart';
import 'package:cluemap/features/agent/component/agent_sheet_header.dart';
import 'package:cluemap/features/agent/operation/send_handler.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/search_suggestion.dart';
import 'package:cluemap/features/home/modal/home_modal_state.dart';
import 'package:cluemap/features/main_navigation.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';
import 'package:cluemap/features/bottom_nav_bar_height.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:cluemap/features/agent/component/input_area/search_suggestion/state_search_suggestion.dart';

class AgentSheet extends ConsumerStatefulWidget {
  const AgentSheet({
    super.key,
    this.scrollController,
    this.dragController,
    required this.isStackActive,
    this.initialChatId,
    this.initialImageFiles,
  });

  final ScrollController? scrollController;
  final DraggableScrollableController? dragController;

  /// In [HomeSheetStackOverlay], only the top layer is `true` so scroll and
  /// suggestions attach to the sheet.
  final bool isStackActive;

  final String? initialChatId;
  final List<MultiImageFile>? initialImageFiles;

  @override
  ConsumerState<AgentSheet> createState() => _AgentSheetState();
}

class _AgentSheetState extends ConsumerState<AgentSheet> {
  // --- sheet state ---
  bool _isGenerating = false;
  // InputArea height for ListView bottom padding
  double _inputAreaHeight = 80.0;
  // delay SearchSuggestion display (keyboard/input area animation)
  bool _isSuggestionDelayed = true;
  // current sheet height (0.0 ~ 1.0)
  double currentHeight = 1.0;

  // --- derived ---
  String get _chatId => ref.watch(selectedAgentChatIdProvider) ?? '';

  // ------------------------------ Lifecycle ------------------------------
  @override
  void initState() {
    super.initState();
    // initState内でrefを使用するため、Future.microtask等でラップするか、
    // あるいはビルドフェーズまで待つ。ここでは初期化処理を別メソッドに。
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeChat());
    _scheduleSuggestionDisplay();
    _setupDragControllerListener();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AgentSheet oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isStackActive && !widget.isStackActive) {
      _unfocus();
    }
  }

  void _scheduleSuggestionDisplay() {
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isSuggestionDelayed = false);
    });
  }

  void _setupDragControllerListener() {
    widget.dragController?.addListener(() {
      final newSize = widget.dragController!.size;
      _handleKeyboardDismissOnDrag(newSize);
      _updateCurrentHeight(newSize);
    });
  }

  void _handleKeyboardDismissOnDrag(double newSize) {
    // キーボードを閉じる判定：
    // 前回高さより小さくなっている（＝下にドラッグしている）場合のみUnfocusする
    // かつ、一定以上開いていた状態（>0.5）から下がってきた場合
    if (newSize < currentHeight && currentHeight > 0.5 && newSize < 0.95) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) FocusScope.of(context).unfocus();
      });
    }
  }

  void _updateCurrentHeight(double newSize) {
    if (currentHeight != newSize && mounted) {
      setState(() => currentHeight = newSize);
    }
  }

  // ------------------------------ modal operations ------------------------------
  void _modalMaximize() {
    final dragController = widget.dragController!;
    if (dragController.isAttached && dragController.size < 0.95) {
      dragController.animateTo(
        1.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _modalHalfSize() {
    final dragController = widget.dragController!;
    dragController.animateTo(
      0.5,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _bindSheetListeners() {
    ref.listen(sheetStackProvider, (prev, next) {
      if (next.isEmpty) _unfocus();
    });
  }

  void _unfocus() {
    FocusScope.of(context).unfocus();
  }

  // ------------------------------ chat operations ------------------------------
  void _initializeChat() {
    final chats = ref.read(agentChatsProvider);
    if (widget.initialChatId != null &&
        widget.initialChatId!.isNotEmpty &&
        chats.any((c) => c.id == widget.initialChatId)) {
      ref.read(selectedAgentChatIdProvider.notifier).state =
          widget.initialChatId;
    } else if (ref.read(selectedAgentChatIdProvider) == null) {
      final newId = createNewAgentChat(ref);
      ref.read(selectedAgentChatIdProvider.notifier).state = newId;
    }
  }

  /// 1. Append user message to chat.
  /// 2. Stream agent reply via Coordinator; update last message on each chunk.
  Future<void> _executeSend(
      String text, List<MultiImageFile> imageFiles) async {
    _modalMaximize();

    setState(() => _isGenerating = true);
    _unfocus();

    final l10n = AppLocalizations.of(context)!;
    final errorMessage = l10n.agent_error_general;

    await executeAgentSheetSend(
      ref,
      chatId: _chatId,
      text: text,
      imageFiles: imageFiles,
      onStreamUpdate: (updated) {
        if (mounted) {
          final chat = getCurrentAgentChat(ref, _chatId);
          if (chat.messages.isNotEmpty) {
            setState(
              () => chat.messages[chat.messages.length - 1] = updated,
            );
          }
        }
      },
      onComplete: () {
        if (mounted) setState(() => _isGenerating = false);
      },
      onError: () {
        // no-op: errors are handled inside the stream operation layer
      },
      errorMessage: errorMessage,
      onToolResults: (results) {
        if (mounted && results.any((r) => r.toolName == 'search_place')) {
          _modalHalfSize();
        }
      },
    );
  }

  // ---------------------------------- build ------------------------------------
  @override
  Widget build(BuildContext context) {
    _bindSheetListeners();

    // --- layout & data ---
    final bottomPadding = bottomPaddingWithKeyboard(context);
    final currentChat = getCurrentAgentChat(ref, _chatId);

    // if the current chat ID is set but not found in the list (deleted, etc.),
    // or the ID is empty, create a new chat and reset it.
    if ((_chatId.isNotEmpty && currentChat.id.isEmpty) || _chatId.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final newId = createNewAgentChat(ref);
        ref.read(selectedAgentChatIdProvider.notifier).state = newId;
      });
    }

    // --- visibility flags ---
    final screenHeight = MediaQuery.of(context).size.height;
    final inputThreshold = 0.25 + _inputAreaHeight / screenHeight;
    final isInputVisible = currentHeight > inputThreshold;

    final inputText = ref.watch(inputTextForSuggestionProvider);
    final isChatLike = inputText.length > 50 ||
        inputText.contains('\n') ||
        inputText.contains('。') ||
        inputText.contains('.') ||
        inputText.contains('、') ||
        inputText.contains(',');

    // 送信直後は入力が先に空になるため messages より前に再ビルドされ、
    // messages.isEmpty だけだと候補が一瞬再表示される。入力が空・生成中は出さない。
    final isShowSuggestion = currentChat.messages.isEmpty &&
        !_isSuggestionDelayed &&
        !isChatLike &&
        inputText.trim().isNotEmpty &&
        !_isGenerating;

    return Stack(
      children: [
        AgentSheetChatList(
          messages: currentChat.messages,
          isGenerating: _isGenerating,
          padding: EdgeInsets.only(
            top: 36.0,
            left: 16.0,
            right: 16.0,
            bottom: _inputAreaHeight + bottomPadding,
          ),
          scrollController: widget.scrollController,
          isShowSuggestion: isShowSuggestion,
        ),
        // Search Suggestion
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          bottom: _inputAreaHeight + bottomPadding,
          child: AnimatedOpacity(
            opacity: isShowSuggestion && currentHeight > 0.95 ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 120),
            child: IgnorePointer(
              ignoring: !isShowSuggestion,
              child: SearchSuggestionView(
                dragController: widget.dragController,
                scrollController:
                    isShowSuggestion ? widget.scrollController : null,
                onTapSuggestionItem: _modalHalfSize,
              ),
            ),
          ),
        ),
        // Input Area
        AnimatedSlide(
          offset: isInputVisible ? Offset.zero : const Offset(0, 1.2),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(
                left: 12.0,
                right: 12.0,
                bottom: bottomPadding,
              ),
              child: InputArea(
                onSend: _executeSend,
                onFocus: _modalMaximize,
                onUnfocus: _unfocus,
                initialImages: widget.initialImageFiles,
                autofocus: widget.isStackActive,
                // 入力エリア自体の高さの変化を検知して親に通知
                onInputAreaHeightChanged: (height) {
                  if (mounted) {
                    setState(() {
                      _inputAreaHeight = height;
                    });
                  }
                },
              ),
            ),
          ),
        ),
        Positioned(
          top: 8.0,
          left: 12.0,
          right: 12.0,
          child: AgentSheetHeader(
            dragController: widget.dragController,
            onMenuPressed: () {
              _modalMaximize();
              MainNavigation.scaffoldKey.currentState?.openDrawer();
            },
            onClosePressed: () {
              ref.read(sheetStackProvider.notifier).pop();
            },
          ),
        ),
      ],
    );
  }
}
