import 'package:chat_app/mark_as_read.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'message.dart';
import 'package:intl/intl.dart';

class ChatBubble extends StatelessWidget {
  final Message message;
  const ChatBubble({Key? key, required this.message}) : super(key: key);

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) {
      return DateFormat('HH:mm').format(date);
    } else {
      return DateFormat('dd.MM HH:mm').format(date);
    }
  }

  void _copyToClipboard(BuildContext context) {
    Clipboard.setData(ClipboardData(text: message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Скопировано'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMine = message.isMine;
    final bubbleColor = isMine
        ? Colors.blue.shade600
        : Colors.grey.shade800;
    final textColor = Colors.white;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: isMine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMine) ...[
            _buildMessageContent(bubbleColor, textColor, context),
            const SizedBox(width: 8),
            _buildTimeAndStatus(),
          ],
          if (isMine) ...[
            _buildTimeAndStatus(),
            const SizedBox(width: 8),
            _buildMessageContent(bubbleColor, textColor, context),
          ],
        ],
      ),
    );
  }

  Widget _buildMessageContent(Color bubbleColor, Color textColor, BuildContext context) {
    return Flexible(
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Material(
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: message.isMine
                ? const Radius.circular(20)
                : const Radius.circular(4),
            bottomRight: message.isMine
                ? const Radius.circular(4)
                : const Radius.circular(20),
          ),
          color: bubbleColor,
          elevation: 2,
          child: InkWell(
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: message.isMine
                  ? const Radius.circular(20)
                  : const Radius.circular(4),
              bottomRight: message.isMine
                  ? const Radius.circular(4)
                  : const Radius.circular(20),
            ),
            onTap: () => _copyToClipboard(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    message.content,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeAndStatus() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: message.isMine
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          _formatTime(message.createAt),
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 2),
        MarkAsRead(message: message),
      ],
    );
  }
}