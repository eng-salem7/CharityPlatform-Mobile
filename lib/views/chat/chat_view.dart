import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';
import '../../controllers/chat_controller.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/chat_message_model.dart';
import '../widgets/app_image.dart';

class ChatView extends StatefulWidget {
  final int requestId;
  final String otherUserName;
  final String? otherUserPhone;
  final String? otherUserAvatar;
  final String donationTitle;
  final String otherUserRole; // المتبرع أو المستفيد

  const ChatView({
    super.key,
    required this.requestId,
    required this.otherUserName,
    this.otherUserPhone,
    this.otherUserAvatar,
    required this.donationTitle,
    required this.otherUserRole,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _picker = ImagePicker();

  // Audio Recording & Playback
  late final AudioRecorder _audioRecorder;
  late final AudioPlayer _audioPlayer;

  bool _isRecordingVoice = false;
  int _voiceRecordSeconds = 0;
  Timer? _voiceTimer;
  String? _currentRecordingPath;

  int? _currentlyPlayingMessageId;
  Duration _currentAudioPosition = Duration.zero;
  Duration _currentAudioTotalDuration = Duration.zero;
  PlayerState _playerState = PlayerState.stopped;

  bool _showStickers = false;

  final List<String> _stickerList = [
    '🤲 جزاك الله خيراً وبورك فيك',
    '🎁 تم الاستلام بحمد الله وفضله',
    '❤️ بارك الله فيك وفي مالك وأهلك',
    '🚚 أنا في الطريق الآن للاستلام',
    '📍 وصلت للموقع المتفق عليه',
    '🤝 شكراً جزيلاً لتعاونكم',
    '🌟 كتب الله أجرك وضاعف حسناتك',
    '👍 تم الاتفاق والموعد مؤكد',
    '🙏 تقبل الله طاعتكم وصدقاتكم',
    '📦 تم تجهيز التبرع بكل عناية',
  ];

  @override
  void initState() {
    super.initState();
    _audioRecorder = AudioRecorder();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
          if (state == PlayerState.completed || state == PlayerState.stopped) {
            _currentlyPlayingMessageId = null;
            _currentAudioPosition = Duration.zero;
          }
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((pos) {
      if (mounted) {
        setState(() => _currentAudioPosition = pos);
      }
    });

    _audioPlayer.onDurationChanged.listen((dur) {
      if (mounted) {
        setState(() => _currentAudioTotalDuration = dur);
      }
    });

    final chatController = context.read<ChatController>();
    chatController.fetchMessages(widget.requestId);
    chatController.startPolling(widget.requestId);
  }

  @override
  void dispose() {
    context.read<ChatController>().stopPolling();
    _audioRecorder.dispose();
    _audioPlayer.dispose();
    _textController.dispose();
    _scrollController.dispose();
    _voiceTimer?.cancel();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendTextMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    final chatController = context.read<ChatController>();
    final success = await chatController.sendMessage(
      requestId: widget.requestId,
      content: text,
      messageType: 'text',
    );

    if (success) {
      _scrollToBottom();
    }
  }

  Future<void> _pickAndSendImage({required bool isViewOnce, required ImageSource source}) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );

      if (picked == null) return;

      final bytes = await File(picked.path).readAsBytes();
      final base64String = 'data:image/jpeg;base64,${base64Encode(bytes)}';

      if (!mounted) return;
      final chatController = context.read<ChatController>();
      final success = await chatController.sendMessage(
        requestId: widget.requestId,
        content: isViewOnce ? '📷 صورة (عرض لمرة واحدة)' : '📷 صورة',
        messageType: isViewOnce ? 'view_once' : 'image',
        mediaData: base64String,
        isViewOnce: isViewOnce,
      );

      if (success) {
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرسال الصورة: $e')),
        );
      }
    }
  }

  Future<void> _pickAndSendVideo() async {
    try {
      final picked = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 1),
      );

      if (picked == null) return;

      final bytes = await File(picked.path).readAsBytes();
      final base64String = 'data:video/mp4;base64,${base64Encode(bytes)}';

      if (!mounted) return;
      final chatController = context.read<ChatController>();
      final success = await chatController.sendMessage(
        requestId: widget.requestId,
        content: '🎥 مقطع فيديو',
        messageType: 'video',
        mediaData: base64String,
      );

      if (success) {
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر إرسال الفيديو: $e')),
        );
      }
    }
  }

  void _sendSticker(String stickerText) async {
    setState(() => _showStickers = false);
    final chatController = context.read<ChatController>();
    final success = await chatController.sendMessage(
      requestId: widget.requestId,
      content: stickerText,
      messageType: 'sticker',
    );

    if (success) {
      _scrollToBottom();
    }
  }

  // --- Real Audio Recording Methods ---
  Future<void> _startVoiceRecording() async {
    try {
      final status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('يرجى منح إذن الميكروفون لتسجيل الصوت')),
          );
        }
        return;
      }

      if (await _audioRecorder.hasPermission()) {
        final tempDir = await getTemporaryDirectory();
        final path = '${tempDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
        _currentRecordingPath = path;

        await _audioRecorder.start(
          const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 128000, sampleRate: 44100),
          path: path,
        );

        setState(() {
          _isRecordingVoice = true;
          _voiceRecordSeconds = 0;
        });

        _voiceTimer?.cancel();
        _voiceTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() => _voiceRecordSeconds++);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في بدء التسجيل: $e')),
        );
      }
    }
  }

  Future<void> _cancelVoiceRecording() async {
    _voiceTimer?.cancel();
    try {
      await _audioRecorder.stop();
    } catch (_) {}

    setState(() {
      _isRecordingVoice = false;
      _voiceRecordSeconds = 0;
      _currentRecordingPath = null;
    });
  }

  Future<void> _finishAndSendVoiceRecording() async {
    _voiceTimer?.cancel();
    final durationSec = _voiceRecordSeconds > 0 ? _voiceRecordSeconds : 1;

    try {
      final path = await _audioRecorder.stop();
      setState(() {
        _isRecordingVoice = false;
        _voiceRecordSeconds = 0;
      });

      if (path != null && File(path).existsSync()) {
        final bytes = await File(path).readAsBytes();
        final base64Audio = 'data:audio/m4a;base64,${base64Encode(bytes)}';

        if (!mounted) return;
        final chatController = context.read<ChatController>();
        final success = await chatController.sendMessage(
          requestId: widget.requestId,
          content: '🎙️ رسالة صوتية ($durationSec ثانية)',
          messageType: 'audio',
          mediaData: base64Audio,
          duration: durationSec,
        );

        if (success) {
          _scrollToBottom();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ في حفظ وإرسال التسجيل: $e')),
        );
      }
    }
  }

  // --- Real Audio Playback Methods ---
  Future<void> _togglePlayAudio(ChatMessageModel msg) async {
    if (_currentlyPlayingMessageId == msg.id && _playerState == PlayerState.playing) {
      await _audioPlayer.pause();
      setState(() => _playerState = PlayerState.paused);
      return;
    }

    if (_currentlyPlayingMessageId == msg.id && _playerState == PlayerState.paused) {
      await _audioPlayer.resume();
      setState(() => _playerState = PlayerState.playing);
      return;
    }

    // Play new audio
    final mediaUrl = msg.fullMediaUrl;
    if (mediaUrl != null && mediaUrl.isNotEmpty) {
      setState(() {
        _currentlyPlayingMessageId = msg.id;
        _currentAudioPosition = Duration.zero;
      });

      try {
        if (mediaUrl.startsWith('data:audio') || mediaUrl.startsWith('data:')) {
          final cleanBase64 = mediaUrl.contains(',') ? mediaUrl.split(',').last : mediaUrl;
          final bytes = base64Decode(cleanBase64.trim());
          await _audioPlayer.play(BytesSource(bytes));
        } else {
          await _audioPlayer.play(UrlSource(mediaUrl));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('تعذر تشغيل التسجيل الصوتي: $e')),
          );
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الملف الصوتي غير متوفر')),
      );
    }
  }

  void _showAttachmentPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Wrap(
              spacing: 16,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                _buildAttachmentOption(
                  icon: Icons.camera_alt,
                  color: const Color(0xFFE91E63),
                  label: 'كاميرا لحظية',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndSendImage(isViewOnce: false, source: ImageSource.camera);
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.photo_library,
                  color: const Color(0xFF9C27B0),
                  label: 'معرض الصور',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndSendImage(isViewOnce: false, source: ImageSource.gallery);
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.looks_one,
                  color: const Color(0xFF00A884),
                  label: 'صورة أبو فتحة (1)',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndSendImage(isViewOnce: true, source: ImageSource.gallery);
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.videocam,
                  color: const Color(0xFF2196F3),
                  label: 'مقطع فيديو',
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickAndSendVideo();
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.emoji_emotions,
                  color: const Color(0xFFFF9800),
                  label: 'ملصقات التبرع',
                  onTap: () {
                    Navigator.pop(ctx);
                    setState(() => _showStickers = true);
                  },
                ),
                _buildAttachmentOption(
                  icon: Icons.mic,
                  color: const Color(0xFF4CAF50),
                  label: 'تسجيل صوتي',
                  onTap: () {
                    Navigator.pop(ctx);
                    _startVoiceRecording();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color.withAlpha(30),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _openViewOnceImage(ChatMessageModel message) {
    if (message.isOpened && !message.isMe) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم فتح هذه الصورة مسبقاً وانتهت صلاحية عرضها!')),
      );
      return;
    }

    final imageUrl = message.fullMediaUrl;
    if (imageUrl == null || imageUrl.isEmpty) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.black,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              InteractiveViewer(
                maxScale: 4.0,
                child: Center(
                  child: AppImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.looks_one, color: Color(0xFF00A884), size: 18),
                      SizedBox(width: 6),
                      Text('صورة ذاتية الاختفاء', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 20,
                child: CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () {
                      Navigator.pop(ctx);
                      if (!message.isMe) {
                        context.read<ChatController>().openViewOnce(message.id);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showRegularImage(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              child: Center(
                child: AppImage(imageUrl: imageUrl, fit: BoxFit.contain, width: double.infinity),
              ),
            ),
            Positioned(
              top: 40,
              left: 20,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatController = context.watch<ChatController>();
    final messages = chatController.messages;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: isDark ? const Color(0xFF1F2C34) : const Color(0xFF008069),
        foregroundColor: Colors.white,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: Colors.white24,
              child: Text(
                widget.otherUserName.isNotEmpty ? widget.otherUserName[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.otherUserName,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${widget.otherUserRole} • ${widget.donationTitle}',
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (widget.otherUserPhone != null && widget.otherUserPhone!.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.phone),
              tooltip: 'اتصال هاتفياً',
              onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.otherUserPhone!));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم نسخ رقم هاتف ${widget.otherUserName}: ${widget.otherUserPhone}')),
                );
              },
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF0B141A) : const Color(0xFFEFEAE2),
          image: const DecorationImage(
            image: AssetImage('assets/images/pattern.png'),
            fit: BoxFit.cover,
            opacity: 0.05,
          ),
        ),
        child: Column(
          children: [
            // Security / Coordination Banner
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF182229) : const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark ? Colors.white12 : const Color(0xFFFFEEBA),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline, size: 16, color: AppColors.primaryDark),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'محادثة مباشرة لتنسيق استلام تبرع "${widget.donationTitle}".',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : const Color(0xFF856404),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Messages List
            Expanded(
              child: chatController.isLoading && messages.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : messages.isEmpty
                      ? Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.symmetric(horizontal: 40),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF182229) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.mark_chat_read_outlined, color: AppColors.primary, size: 40),
                                const SizedBox(height: 8),
                                const Text(
                                  'تم تأكيد الطلب!',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'يمكنك الآن التنسيق مع ${widget.otherUserName} لتسليم واستلام التبرع بكل سهولة.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            return _buildMessageBubble(msg, isDark);
                          },
                        ),
            ),

            // Stickers Tray if opened
            if (_showStickers) _buildStickersDrawer(isDark),

            // Voice Recording Bar or Input Bar
            if (_isRecordingVoice)
              _buildVoiceRecordingBar(isDark)
            else
              _buildInputBar(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg, bool isDark) {
    final isMe = msg.isMe;
    final bubbleColor = isMe
        ? (isDark ? const Color(0xFF005C4B) : const Color(0xFFE7FFDB))
        : (isDark ? const Color(0xFF202C33) : Colors.white);
    final textColor = isDark ? Colors.white : Colors.black87;

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: Radius.circular(isMe ? 14 : 2),
            bottomRight: Radius.circular(isMe ? 2 : 14),
          ),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 1, offset: Offset(0, 1)),
          ],
        ),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // Render Based on Message Type
            if (msg.messageType == 'view_once') ...[
              _buildViewOnceMessageBubble(msg, isDark),
            ] else if (msg.messageType == 'image' && msg.fullMediaUrl != null) ...[
              _buildImageMessageBubble(msg),
            ] else if (msg.messageType == 'video') ...[
              _buildVideoMessageBubble(msg),
            ] else if (msg.messageType == 'audio') ...[
              _buildAudioMessageBubble(msg, isDark),
            ] else if (msg.messageType == 'sticker') ...[
              _buildStickerMessageBubble(msg),
            ] else ...[
              Text(
                msg.content ?? '',
                style: TextStyle(color: textColor, fontSize: 14.5, height: 1.3),
              ),
            ],

            const SizedBox(height: 3),

            // Timestamp and Double Check
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormatter.formatTime(msg.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: isDark ? Colors.white60 : Colors.black45,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.done_all,
                    size: 14,
                    color: msg.isRead ? const Color(0xFF53BDEB) : (isDark ? Colors.white60 : Colors.black45),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewOnceMessageBubble(ChatMessageModel msg, bool isDark) {
    final isOpened = msg.isOpened;

    return InkWell(
      onTap: () => _openViewOnceImage(msg),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? Colors.black26 : Colors.black.withAlpha(12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isOpened ? Colors.grey : const Color(0xFF00A884),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOpened ? Colors.grey : const Color(0xFF00A884),
              ),
              child: Icon(
                isOpened ? Icons.check : Icons.looks_one,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOpened ? 'تم الفتح (صورة منتهية)' : 'صورة (عرض لمرة واحدة)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isOpened ? Colors.grey : (isDark ? Colors.white : const Color(0xFF00A884)),
                  ),
                ),
                Text(
                  isOpened ? 'لا يمكن إعادة فتح الصورة' : 'انقر للعرض بالحجم الكامل',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageMessageBubble(ChatMessageModel msg) {
    return InkWell(
      onTap: () => _showRegularImage(msg.fullMediaUrl!),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppImage(
          imageUrl: msg.fullMediaUrl!,
          width: 220,
          height: 200,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildVideoMessageBubble(ChatMessageModel msg) {
    return Container(
      width: 220,
      height: 140,
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: Colors.white30,
              child: Icon(Icons.play_arrow, color: Colors.white, size: 28),
            ),
            SizedBox(height: 6),
            Text('مقطع فيديو', style: TextStyle(color: Colors.white, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioMessageBubble(ChatMessageModel msg, bool isDark) {
    final isThisPlaying = _currentlyPlayingMessageId == msg.id && _playerState == PlayerState.playing;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFF00A884),
            child: IconButton(
              icon: Icon(isThisPlaying ? Icons.pause : Icons.play_arrow, color: Colors.white, size: 22),
              padding: EdgeInsets.zero,
              onPressed: () => _togglePlayAudio(msg),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(
                  20,
                  (index) => Container(
                    width: 3,
                    height: (index % 5 + 1) * 3.5 + (isThisPlaying ? 4 : 0),
                    margin: const EdgeInsets.symmetric(horizontal: 1.5),
                    decoration: BoxDecoration(
                      color: isThisPlaying
                          ? const Color(0xFF00A884)
                          : (isDark ? Colors.white70 : Colors.black54),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.mic, size: 12, color: Color(0xFF00A884)),
                  const SizedBox(width: 4),
                  Text(
                    isThisPlaying
                        ? '${_currentAudioPosition.inMinutes}:${(_currentAudioPosition.inSeconds % 60).toString().padLeft(2, '0')}'
                        : '0:${(msg.duration ?? 3).toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStickerMessageBubble(ChatMessageModel msg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withAlpha(60)),
      ),
      child: Text(
        msg.content ?? '',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStickersDrawer(bool isDark) {
    return Container(
      height: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2C34) : Colors.white,
        border: Border(top: BorderSide(color: isDark ? Colors.white12 : Colors.grey.shade300)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('ملصقات وعبارات سريعة:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                onPressed: () => setState(() => _showStickers = false),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 3.6,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: _stickerList.length,
              itemBuilder: (ctx, idx) {
                final sticker = _stickerList[idx];
                return InkWell(
                  onTap: () => _sendSticker(sticker),
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.primary.withAlpha(40)),
                    ),
                    child: Text(
                      sticker,
                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceRecordingBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: isDark ? const Color(0xFF1F2C34) : Colors.white,
      child: Row(
        children: [
          const Icon(Icons.fiber_manual_record, color: Colors.red, size: 20),
          const SizedBox(width: 8),
          Text(
            'جاري التسجيل الصوتي... 0:${_voiceRecordSeconds.toString().padLeft(2, '0')}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13),
          ),
          const Spacer(),
          TextButton(
            onPressed: _cancelVoiceRecording,
            child: const Text('إلغاء', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFF00A884),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white, size: 18),
              onPressed: _finishAndSendVoiceRecording,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2C34) : const Color(0xFFF0F2F5),
      ),
      child: Row(
        children: [
          // Emoji / Stickers Button
          IconButton(
            icon: Icon(_showStickers ? Icons.keyboard : Icons.emoji_emotions_outlined),
            color: isDark ? Colors.white70 : Colors.black54,
            onPressed: () => setState(() => _showStickers = !_showStickers),
          ),

          // Text Field Container
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A3942) : Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      maxLines: 4,
                      minLines: 1,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendTextMessage(),
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالة للتنسيق...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),

                  // Attachment Clip
                  IconButton(
                    icon: const Icon(Icons.attach_file, size: 22),
                    color: isDark ? Colors.white70 : Colors.black54,
                    onPressed: () => _showAttachmentPicker(context),
                  ),

                  // Camera Direct Button
                  IconButton(
                    icon: const Icon(Icons.camera_alt_outlined, size: 22),
                    color: isDark ? Colors.white70 : Colors.black54,
                    onPressed: () => _pickAndSendImage(isViewOnce: false, source: ImageSource.camera),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Mic or Send Button
          CircleAvatar(
            radius: 23,
            backgroundColor: const Color(0xFF00A884),
            child: IconButton(
              icon: Icon(
                _textController.text.trim().isNotEmpty ? Icons.send : Icons.mic,
                color: Colors.white,
                size: 20,
              ),
              onPressed: () {
                if (_textController.text.trim().isNotEmpty) {
                  _sendTextMessage();
                } else {
                  _startVoiceRecording();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
