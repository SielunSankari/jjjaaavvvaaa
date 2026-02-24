import 'package:chat_app/message.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'app_service.dart';

class MarkAsRead extends StatelessWidget {
  final Message message;
  const MarkAsRead({Key? key, required this.message}) : super(key: key);

  final _markRead = const Icon(
    Icons.done_all,
    color: Colors.blue,
    size: 16.0,
  );

  final _markUnRead = const Icon(
    Icons.done,
    color: Colors.grey,
    size: 16.0,
  );

  Future<Widget> _getMark(BuildContext context) async {
    if (message.isMine == false) {
      if (message.markAsRead == false) {
        final appService = context.read<AppService>();
        await appService.markAsRead(message.id);
      }
      return const SizedBox.shrink();
    }

    if (message.isMine == true) {
      return message.markAsRead ? _markRead : _markUnRead;
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _getMark(context),
      builder: (ctx, snapshot) {
        if (snapshot.hasData) {
          return snapshot.data as Widget;
        }
        return const SizedBox.shrink();
      },
    );
  }
}