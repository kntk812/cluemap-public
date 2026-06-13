import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cluemap/features/agent/class/class_agent_message.dart';
import 'package:cluemap/shared/theme/light_theme.dart';
import 'package:cluemap/features/agent/component/input_area/image/page_image_preview.dart';
import 'package:cluemap/shared/image/app_image.dart';
import 'package:cluemap/shared/image/class_multi_image_file.dart';

class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final AgentMessage message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User part
          if (message.message.isNotEmpty || message.imageFiles.isNotEmpty)
            _UserBubble(
              message: message.message,
              imageFiles: message.imageFiles,
            ),

          if (message.message.isNotEmpty && message.response != null)
            const SizedBox(height: 24), // 送信文と回答の間の余白

          // Agent part
          if (message.response != null && message.response!.isNotEmpty)
            _AgentBubble(text: message.response!, isError: message.isError),
        ],
      ),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble({required this.message, required this.imageFiles});

  final String message;
  final List<MultiImageFile> imageFiles;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight, // 右寄せ
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.8, // 横幅の80%までに制限
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (imageFiles.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.end,
                  children: imageFiles
                      .map((img) => _buildImage(context, img, imageFiles))
                      .toList(),
                ),
              ),
            if (message.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Color(0xFFF4F4F4),
                  borderRadius: BorderRadius.circular(20), // 丸みのあるカプセル型
                ),
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(BuildContext context, MultiImageFile img,
      List<MultiImageFile> allImages) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => PageImagePreview(imageFiles: allImages)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: ImageFromMultiImageFile(
          image: img,
          width: 120,
          height: 120,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _AgentBubble extends StatelessWidget {
  const _AgentBubble({required this.text, this.isError = false});

  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final errorColor = theme.colorScheme.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isError)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Icon(Symbols.error_outline, color: errorColor, size: 20),
                const SizedBox(width: 4),
                Text(
                  'Error',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: errorColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        // メインコンテンツ（Markdown）
        SizedBox(
          width: double.infinity,
          child: MarkdownBody(
            data: text,
            selectable: true,
            onTapLink: (text, href, title) async {
              if (href != null) {
                final uri = Uri.parse(href);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              }
            },
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              p: theme.textTheme.bodyLarge?.copyWith(
                color: isError ? errorColor : null,
              ),
              h1: theme.textTheme.headlineLarge?.copyWith(
                color: isError ? errorColor : null,
              ),
              listBullet: theme.textTheme.bodyLarge?.copyWith(
                color: isError ? errorColor : null,
              ),
              // Markdownのリストやコードブロックのスタイルもここで調整可能
            ),
          ),
        ),
        // アクションボタン（Good/Bad/Copyなど）
        if (!isError)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              children: [
                _ActionButton(
                  icon: Symbols.content_copy_rounded,
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: text));
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 20, weight: 500, opticalSize: 18, color: gray),
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
    );
  }
}
