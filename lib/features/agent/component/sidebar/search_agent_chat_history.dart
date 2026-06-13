import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class SearchAgentChatHistory extends StatefulWidget {
  const SearchAgentChatHistory({
    super.key,
    this.onSearch,
    this.onCancel,
  });

  final VoidCallback? onSearch;
  final VoidCallback? onCancel;
  @override
  State<SearchAgentChatHistory> createState() => _SearchAgentChatHistoryState();
}

class _SearchAgentChatHistoryState extends State<SearchAgentChatHistory> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        widget.onSearch?.call();
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: const Color(0x257F8A8A),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: _focusNode.hasFocus
                ? () {
                    _focusNode.unfocus();
                    widget.onCancel?.call();
                  }
                : null,
            child: Icon(
              _focusNode.hasFocus ? Symbols.arrow_back_rounded : Symbols.search_rounded,
              size: 24,
              opticalSize: 20,
              color: const Color(0xFF7F8A8A),
              weight: 500,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: l10n.location_search,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: Colors.transparent,
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}