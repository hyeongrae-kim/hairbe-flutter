import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class TestScreen extends StatefulWidget {
  final String path;

  const TestScreen({
    required this.path,
    Key? key,
  }) : super(key: key);

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  @override
  void dispose() {
    // TODO: implement dispose
    print('dispose');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return DefaultLayout(
      appbar: AppBar(),
      child: Center(
        child: Image.file(File(widget.path), fit: BoxFit.fitWidth,),
      ),
    );
  }
}

class StatefulOne extends StatefulWidget {
  const StatefulOne({Key? key}) : super(key: key);

  @override
  State<StatefulOne> createState() => _StatefulOneState();
}

class _StatefulOneState extends State<StatefulOne> {
  @override
  void dispose() {
    // TODO: implement dispose
    print('dispose one');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}

class StatefulTwo extends StatefulWidget {
  const StatefulTwo({Key? key}) : super(key: key);

  @override
  State<StatefulTwo> createState() => _StatefulTwoState();
}

class _StatefulTwoState extends State<StatefulTwo> {
  @override
  void dispose() {
    // TODO: implement dispose
    print('dispose two');

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}

class _StatefulWidget3 extends StatefulWidget {
  const _StatefulWidget3({Key? key}) : super(key: key);

  @override
  State<_StatefulWidget3> createState() => _StatefulWidget3State();
}

class _StatefulWidget3State extends State<_StatefulWidget3> {
  @override
  void dispose() {
    // TODO: implement dispose
    print('dispose3');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
