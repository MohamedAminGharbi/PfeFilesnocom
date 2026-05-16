// Displays the messaging interface for a specific community chat room.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:image_picker/image_picker.dart';
import 'package:file_selector/file_selector.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/api_service.dart';

class ChatRoomScreen extends StatefulWidget {
  final Map<String, dynamic> room;

  const ChatRoomScreen({super.key, required this.room});

  @override
  State<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends State<ChatRoomScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _messages = [];
  bool _isLoading = true;
  bool _isUploading = false;
  String _userId = '';
  String _userName = '';
  String _userRole = '';
  String _userAvatar = '';

  late IO.Socket _socket;

  @override
  void initState() {
    super.initState();
    _initUserAndChat();
  }

  Future<void> _initUserAndChat() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('user_id') ?? '';
    _userName = prefs.getString('user_name') ?? 'User';
    _userRole = prefs.getString('user_role') ?? 'student';
    _userAvatar = prefs.getString('user_profile_picture') ?? '';

    final res = await ApiService.getChatMessages(widget.room['id'].toString());
    if (res['success']) {
      setState(() {
        _messages = res['messages'];
        _isLoading = false;
      });
      _scrollToBottom();
    }

    _connectSocket();
  }

  void _connectSocket() {
    final serverUrl = ApiService.baseUrl.replaceAll('/api', '');
    _socket = IO.io(serverUrl, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
      'extraHeaders': {
        'Bypass-Tunnel-Reminder': 'true'
      }
    });

    _socket.connect();

    _socket.onConnect((_) {
      print('Socket connected: ${_socket.id}');
      _socket.emit('join_room', widget.room['id']);
    });

    _socket.on('new_message', (data) {
      if (mounted) {
        setState(() {
          _messages.add(data);
        });
        _scrollToBottom();
      }
    });
  }

  void _sendMessage({String? attachmentUrl, String? attachmentType, String? fileName}) {
    final text = _msgController.text.trim();
    if (text.isEmpty && attachmentUrl == null) return;

    final msgData = {
      'roomId': widget.room['id'],
      'userId': _userId,
      'content': attachmentType == 'document' ? (fileName ?? 'Document attached') : text,
      'userName': _userName,
      'userRole': _userRole,
      'userAvatar': _userAvatar,
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
    };

    _socket.emit('send_message', msgData);
    _msgController.clear();
  }

  Future<void> _pickAndSendFile() async {

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceBg(context),
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.image, color: AppColors.accentBlue),
              title: Text('Image', style: TextStyle(color: AppColors.mainText(context))),
              onTap: () {
                Navigator.pop(context);
                _uploadMedia(ImageSource.gallery, false);
              },
            ),
            ListTile(
              leading: Icon(Icons.videocam, color: AppColors.accentBlue),
              title: Text("common.videoMessage".tr(), style: TextStyle(color: AppColors.mainText(context))),
              onTap: () {
                Navigator.pop(context);
                _uploadMedia(ImageSource.gallery, true);
              },
            ),
            ListTile(
              leading: Icon(Icons.insert_drive_file, color: AppColors.accentBlue),
              title: Text('Document', style: TextStyle(color: AppColors.mainText(context))),
              onTap: () {
                Navigator.pop(context);
                _uploadDocument();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _uploadDocument() async {
    const XTypeGroup typeGroup = XTypeGroup(label: 'documents');
    final XFile? file = await openFile(acceptedTypeGroups: <XTypeGroup>[typeGroup]);

    if (file != null) {
      File dartFile = File(file.path);
      String fileName = file.name;

      setState(() => _isUploading = true);
      final uploadRes = await ApiService.uploadChatFile(dartFile);
      setState(() => _isUploading = false);

      if (uploadRes['success']) {
        _sendMessage(
          attachmentUrl: uploadRes['fileUrl'],
          attachmentType: 'document',
          fileName: fileName
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(uploadRes['message'] ?? "common.uploadError".tr())),
          );
        }
      }
    }
  }

  Future<void> _uploadMedia(ImageSource source, bool isVideo) async {
    final ImagePicker picker = ImagePicker();
    XFile? pickedFile;

    if (isVideo) {
      pickedFile = await picker.pickVideo(source: source);
    } else {
      pickedFile = await picker.pickImage(source: source);
    }

    if (pickedFile != null) {
      File file = File(pickedFile.path);

      setState(() => _isUploading = true);

      final uploadRes = await ApiService.uploadChatFile(file);

      setState(() => _isUploading = false);

      if (uploadRes['success']) {
        _sendMessage(
          attachmentUrl: uploadRes['fileUrl'],
          attachmentType: uploadRes['fileType']
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(uploadRes['message'] ?? "common.uploadError".tr())),
          );
        }
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 200,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _getFullUrl(String path) {
    if (path.startsWith('http')) return path;
    final serverUrl = ApiService.baseUrl.replaceAll('/api', '');
    return '$serverUrl$path';
  }

  @override
  void dispose() {
    _socket.disconnect();
    _socket.dispose();
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.room['name'], style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.headerText(context))),
            Text('${widget.room['type'].toString().toUpperCase()} ROOM', style: TextStyle(fontSize: 12, color: AppColors.mutedText(context))),
          ],
        ),
        backgroundColor: AppColors.surfaceBg(context),
        elevation: 1,
        iconTheme: IconThemeData(color: AppColors.headerText(context)),
      ),
      body: Column(
        children: [
          Expanded(
             child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                  ? Center(child: Text("community.noNewMessages".tr(), style: TextStyle(color: AppColors.mutedText(context))))
                  : ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        return _buildMessageBubble(_messages[index], _messages[index]['user_id'].toString() == _userId);
                      },
                    ),
          ),
          if (_isUploading)
             Container(
               color: AppColors.surfaceBg(context),
               padding: const EdgeInsets.all(8),
               child: const LinearProgressIndicator(),
             ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(dynamic msg, bool isMe) {
    bool hasAttachment = msg['attachment_url'] != null;
    bool isImage = msg['attachment_type'] == 'image';
    bool isVideo = msg['attachment_type'] == 'video';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundImage: (msg['user_avatar'] != null && msg['user_avatar'].toString().isNotEmpty)
                  ? NetworkImage(_getFullUrl(msg['user_avatar']))
                  : null,
              backgroundColor: AppColors.accentBlue.withValues(alpha: 0.2),
              child: (msg['user_avatar'] == null || msg['user_avatar'].toString().isEmpty)
                  ? Text((msg['user_name'] ?? '?')[0].toUpperCase(), style: TextStyle(fontSize: 12, color: AppColors.accentBlue))
                  : null,
            ),
            const SizedBox(width: 8),
          ],

          Flexible(
            child: Container(
              padding: EdgeInsets.all(hasAttachment ? 4 : 12),
              decoration: BoxDecoration(
                color: isMe ? AppColors.accentBlue : AppColors.cardBg(context),
                borderRadius: BorderRadius.circular(20).copyWith(
                  bottomRight: isMe ? const Radius.circular(4) : const Radius.circular(20),
                  bottomLeft: !isMe ? const Radius.circular(4) : const Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.shadowColor(context), blurRadius: 4, offset: const Offset(0, 2))
                ],
              ),
              child: Column(
                crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  if (!isMe && !hasAttachment)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        msg['user_name'] ?? 'Unknown',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accentBlue),
                      ),
                    ),

                  if (hasAttachment && isImage)
                     ClipRRect(
                       borderRadius: BorderRadius.circular(16),
                       child: Image.network(
                         _getFullUrl(msg['attachment_url']),
                         width: 200,
                         fit: BoxFit.cover,
                         errorBuilder: (c,e,s) => const Icon(Icons.broken_image),
                       ),
                     ),

                  if (hasAttachment && isVideo)
                     Container(
                       width: 200,
                       height: 120,
                       decoration: BoxDecoration(
                         color: Colors.black87,
                         borderRadius: BorderRadius.circular(16),
                       ),
                       child: const Center(
                         child: Icon(Icons.play_circle_fill, color: Colors.white, size: 40),
                       ),
                     ),

                  if (hasAttachment && msg['attachment_type'] == 'document')
                     Container(
                       padding: const EdgeInsets.all(12),
                       decoration: BoxDecoration(
                         color: Colors.black12,
                         borderRadius: BorderRadius.circular(12),
                       ),
                       child: Row(
                         mainAxisSize: MainAxisSize.min,
                         children: [
                           Icon(Icons.insert_drive_file, color: isMe ? Colors.white : AppColors.accentBlue),
                           const SizedBox(width: 8),
                           Flexible(
                             child: Text(
                               msg['content'] ?? 'Document',
                               style: TextStyle(color: isMe ? Colors.white : AppColors.mainText(context)),
                               overflow: TextOverflow.ellipsis,
                             ),
                           ),
                         ],
                       ),
                     ),

                  if (msg['content'] != null && msg['content'].toString().trim().isNotEmpty && msg['attachment_type'] != 'document')
                    Padding(
                      padding: EdgeInsets.only(
                        top: hasAttachment ? 8 : 0,
                        left: hasAttachment ? 8 : 0,
                        right: hasAttachment ? 8 : 0,
                        bottom: hasAttachment ? 4 : 0
                      ),
                      child: Text(
                        msg['content'],
                        style: TextStyle(
                          fontSize: 15,
                          color: isMe ? Colors.white : AppColors.mainText(context),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          if (isMe) const SizedBox(width: 24),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceBg(context),
        boxShadow: [BoxShadow(color: AppColors.shadowColor(context), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.attach_file_rounded, color: AppColors.mutedText(context)),
              onPressed: _isUploading ? null : _pickAndSendFile,
            ),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBg(context),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderColor(context)),
                ),
                child: TextField(
                  controller: _msgController,
                  style: TextStyle(color: AppColors.mainText(context)),
                  decoration: InputDecoration(
                    hintText: "common.writeMessage".tr(),
                    hintStyle: TextStyle(color: AppColors.mutedText(context)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: InputBorder.none,
                  ),
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _sendMessage(),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.accentBlue,
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
