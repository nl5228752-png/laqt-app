import 'dart:async';
import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import '../../features/vault/presentation/widgets/share_receiver_bottom_sheet.dart';

class ShareHandlerService {
  static StreamSubscription? _intentDataStreamSubscription;

  static void initShareListener(BuildContext context) {
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty && context.mounted) {
        _handleSharedMedia(context, value.first);
      }
    }, onError: (err) {});

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty && context.mounted) {
        _handleSharedMedia(context, value.first);
        ReceiveSharingIntent.instance.reset();
      }
    });
  }

  static void _handleSharedMedia(BuildContext context, SharedMediaFile sharedFile) {
    String contentType = 'text';
    String rawContent = sharedFile.path;
    String? mediaPath;

    final pathLower = sharedFile.path.toLowerCase();

    if (sharedFile.type == SharedMediaType.text || sharedFile.type == SharedMediaType.url) {
      rawContent = sharedFile.path;
      if (rawContent.startsWith('http://') || rawContent.startsWith('https://')) {
        contentType = 'link';
      } else {
        contentType = 'text';
      }
    } else if (sharedFile.type == SharedMediaType.image || pathLower.endsWith('.jpg') || pathLower.endsWith('.png') || pathLower.endsWith('.jpeg')) {
      contentType = 'image';
      mediaPath = sharedFile.path;
      rawContent = 'صورة مشاركة: ${sharedFile.path.split('/').last}';
    } else if (pathLower.endsWith('.mp3') || pathLower.endsWith('.m4a') || pathLower.endsWith('.wav') || pathLower.endsWith('.ogg') || pathLower.endsWith('.aac') || pathLower.endsWith('.flac')) {
      contentType = 'audio';
      mediaPath = sharedFile.path;
      rawContent = 'تسجيل صوتي مشارك: ${sharedFile.path.split('/').last}';
    }

    ShareReceiverBottomSheet.show(
      context,
      rawContent: rawContent,
      contentType: contentType,
      mediaPath: mediaPath,
    );
  }

  static void dispose() {
    _intentDataStreamSubscription?.cancel();
  }
}
