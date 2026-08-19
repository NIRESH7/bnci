import 'package:flutter/material.dart';
import 'package:bnci/views/main_dashboard/home/members/chapter_hub.dart';

class ChapterList extends StatelessWidget {
  const ChapterList({super.key, required this.chapterId, required this.title});

  final int chapterId;
  final String title;

  @override
  Widget build(BuildContext context) {
    return ChapterHub(
      chapterId: chapterId,
      title: title,
    );
  }
}
