import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'search_agent_chat_history.dart';
import 'agent_chat_history.dart';
import 'package:cluemap/features/agent/state_agent.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';

class AgentChatSidebar extends ConsumerStatefulWidget {
  const AgentChatSidebar({super.key});

  @override
  ConsumerState<AgentChatSidebar> createState() => _AgentChatSidebarState();
}

class _AgentChatSidebarState extends ConsumerState<AgentChatSidebar> {
  bool _isFullWidth = false;

  void _sideBarMaximize() {
    setState(() {
      _isFullWidth = true;
    });
  }

  void _sideBarMinimize() {
    setState(() {
      _isFullWidth = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: _isFullWidth ? screenWidth : 300,
      child: Drawer(
        backgroundColor: Colors.white,
        elevation: 0,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                    top: 16, left: 16, right: 16, bottom: 8),
                child: SearchAgentChatHistory(
                    onSearch: _sideBarMaximize, onCancel: _sideBarMinimize),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  children: [
                    _buildNewChatButton(),
                    const AgentChatHistory(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewChatButton() {
    return InkWell(
      onTap: () {
        final newId = createNewAgentChat(ref);
        ref.read(selectedAgentChatIdProvider.notifier).state = newId;
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          children: [
            const Icon(
              Symbols.chat_add_on_rounded,
              opticalSize: 24,
              size: 28,
              fill: 1,
              weight: 600,
              color: black,
            ),
            const SizedBox(width: 20),
            Text(
              AppLocalizations.of(context)!.agent_newChat,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
