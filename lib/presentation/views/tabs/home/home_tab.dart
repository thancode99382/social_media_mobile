import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_mobile/presentation/navigation/route_names.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/posts_feed.dart';
import 'package:social_media_mobile/presentation/views/tabs/home/stories_section.dart';
import 'header.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header
              Header(),
              StoriesSection(),
              // _buildStatusInput(),
              PostsFeed(),
              //Stories Section
              //Status Input
              // Posts Feed
            ],
          ),
        ),
      ),
    );
  }
}
