// Serves as the main hub for community features, listing available chat rooms and groups.

import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'widgets/chat_tile.dart';
import 'chat_room_screen.dart';
import 'pages/create_chat_room_page.dart';

class CommunityHub extends StatefulWidget {
  const CommunityHub({super.key});

  @override
  State<CommunityHub> createState() => _CommunityHubState();
}

class _CommunityHubState extends State<CommunityHub> {
  List<dynamic> rooms = [];
  bool isLoading = true;
  bool isTeacher = false;

  @override
  void initState() {
    super.initState();
    _fetchRooms();
  }

  Future<void> _fetchRooms() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('user_role') ?? 'etudiant';
    final res = await ApiService.getChatRooms();
    if (mounted) {
      setState(() {
        if (res['success']) {
          rooms = res['rooms'];
        }
        isTeacher = role == 'enseignant';
        isLoading = false;
      });
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'global': return Icons.public;
      case 'club': return Icons.celebration;
      case 'class': return Icons.school;
      case 'project': return Icons.code_rounded;
      default: return Icons.chat_bubble;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'global': return AppColors.accentBlue;
      case 'club': return AppColors.tileOrange;
      case 'class': return AppColors.tilePurple;
      case 'project': return AppColors.tileGreen;
      default: return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text("community.title".tr(), style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.headerText(context))),
        centerTitle: true,
        backgroundColor: AppColors.surfaceBg(context),
        elevation: 0,
      ),
      body: isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _fetchRooms,
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: rooms.length,
              itemBuilder: (context, index) {
                final room = rooms[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (context) => ChatRoomScreen(room: room),
                    ));
                  },
                  child: ChatTile(
                    title: room['name'],
                    subtitle: 'Rejoindre la discussion',
                    icon: _getIconForType(room['type']),
                    color: _getColorForType(room['type']),
                  ),
                );
              },
            ),
          ),
      floatingActionButton: isTeacher ? FloatingActionButton(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateChatRoomPage()));
        },
        backgroundColor: AppColors.accentBlue,
        child: const Icon(Icons.add_comment_rounded, color: Colors.white),
      ) : null,
    );
  }
}
