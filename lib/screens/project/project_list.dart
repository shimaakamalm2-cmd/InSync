import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/screens/project/project_itemBuilder.dart';
import 'package:insync/services/project_service.dart';
import 'package:insync/widgets/common/app_bar.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/insync_logo_spinner.dart';

class MyProjectsScreen extends StatefulWidget {
  const MyProjectsScreen({super.key});

  @override
  State<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends State<MyProjectsScreen> {

  final ProjectService _projectService = ProjectService();

  List<Project> projects = [];
  bool isLoadingProject = true;

  @override
  void initState() {
    super.initState();
    _loadProjects();
    ProjectService.projectsChanged.addListener(_loadProjects);
  }

  @override
  void dispose() {
    ProjectService.projectsChanged.removeListener(_loadProjects);
    super.dispose();
  }

  Future<void> _loadProjects() async {
    try {
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        //not logged in yet , nothing to load
        if (mounted) setState(() => isLoadingProject = false);
        return;
      }
      final uid = authUser.uid;

      final user = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final data = user.data();
      if (data == null) throw StateError('User profile not found.');
      final profile = UserModel.fromMap(data, uid);
      final result = await _projectService.getProjectsForUser(profile);

      if (!mounted) return;

      setState(() {
        projects = result;
        isLoadingProject = false;
      });
    } catch (e, st) {
      debugPrint('Load projects failed: $e\n$st');
      if (!mounted) return;

      setState(() {
        isLoadingProject = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: InSyncAppBar(title: 'My Projects', showBackButton: true),
        body: AnimatedSwitcher(
          switchInCurve: Curves.easeInOutExpo,
          switchOutCurve: Curves.easeInOut,
          duration: Duration(milliseconds: 500),
          reverseDuration: Duration(milliseconds: 200),
          transitionBuilder: (widget, animation) {
            return ScaleTransition(scale: animation, filterQuality: .high, child: widget,);
          },
          child: isLoadingProject
              ? InSyncLogoSpinner()
              : projects.isEmpty
              ? EmptyFallback()
              : ListView(
            children: [
              SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: InSyncList(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  items: ProjectListItemBuilder.build(context, projects),
                ),
              ),
            ],
          ),
        )
    );
  }
}
