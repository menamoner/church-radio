import 'package:flutter/material.dart';

import 'channels.dart';
import 'controller.dart';

const _colors = <Color>[
  Color(0xFF534AB7), Color(0xFF185FA5), Color(0xFF0F6E56), Color(0xFF993C1D),
  Color(0xFF993556), Color(0xFF854F0B), Color(0xFF3B6D11), Color(0xFF5E5E5E),
];
const _radioIcons = <IconData>[
  Icons.church, Icons.menu_book, Icons.music_note, Icons.favorite,
  Icons.wb_sunny, Icons.volunteer_activism, Icons.record_voice_over, Icons.radio,
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Ctl.I,
      builder: (context, _) {
        final c = Ctl.I;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F6E56),
            foregroundColor: Colors.white,
            title: const Text('راديو الكنيسة',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            actions: [
              IconButton(
                icon: const Icon(Icons.info_outline, size: 20),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
            ],
          ),
          body: Column(children: [
            if (c.message != null)
              Container(
                width: double.infinity,
                color: const Color(0xFFFAEEDA),
                padding: const EdgeInsets.all(14),
                child: Text(c.message!,
                    style: const TextStyle(
                        fontSize: 22, color: Color(0xFF633806), fontWeight: FontWeight.w600)),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                itemCount: c.channels.length,
                itemBuilder: (_, i) => _ChannelCard(i),
              ),
            ),
            const _ControlBar(),
          ]),
        );
      },
    );
  }
}

class _ChannelCard extends StatelessWidget {
  final int i;
  const _ChannelCard(this.i);

  @override
  Widget build(BuildContext context) {
    final c = Ctl.I;
    final ch = c.channels[i];
    final active = c.current == i;
    final on = active && c.playing;
    final color = _colors[i % _colors.length];
    final icon = ch.tv ? Icons.tv : _radioIcons[i % _radioIcons.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: on ? const Color(0xFFFAEEDA) : (active ? const Color(0xFFF1EFE8) : Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
              color: on ? const Color(0xFFBA7517) : Colors.black26, width: on ? 3 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => active ? c.toggle() : c.playIndex(i),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              Container(
                width: 72,
                height: 72,
                decoration:
                    BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
                child: Icon(on ? Icons.volume_up : icon, color: Colors.white, size: 40),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(ch.name,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, height: 1.25)),
                  if (on && c.loading)
                    const Text('جارٍ التحميل...',
                        style: TextStyle(fontSize: 18, color: Colors.black54))
                  else if (on)
                    const Text('شغّال الآن',
                        style: TextStyle(fontSize: 20, color: Color(0xFF854F0B), fontWeight: FontWeight.w600))
                  else if (ch.tv)
                    const Text('قناة تلفزيونية (صوت فقط)',
                        style: TextStyle(fontSize: 16, color: Colors.black54)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _BigBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final double height;
  const _BigBtn(this.icon, this.label, this.bg, this.fg, this.onTap, {this.height = 88});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: SizedBox(
              height: height,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, size: height > 70 ? 38 : 28, color: fg),
                Text(label,
                    style: TextStyle(
                        fontSize: height > 70 ? 20 : 18, fontWeight: FontWeight.bold, color: fg)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ControlBar extends StatelessWidget {
  const _ControlBar();

  @override
  Widget build(BuildContext context) {
    final c = Ctl.I;
    const teal = Color(0xFF0F6E56);
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF1EFE8),
        border: Border(top: BorderSide(color: Colors.black26)),
      ),
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            _BigBtn(c.playing ? Icons.pause : Icons.play_arrow, c.playing ? 'وقّف' : 'شغّل',
                c.playing ? const Color(0xFFA32D2D) : teal, Colors.white, c.toggle),
            _BigBtn(Icons.skip_previous, 'اللي قبلها', teal, Colors.white, c.prev),
            _BigBtn(Icons.skip_next, 'اللي بعدها', teal, Colors.white, c.next),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            _BigBtn(Icons.volume_down, 'أقل', Colors.white, Colors.black87, c.volDown, height: 62),
            _BigBtn(Icons.volume_up, 'أعلى', Colors.white, Colors.black87, c.volUp, height: 62),
            _BigBtn(Icons.bedtime,
                c.sleepAt == null ? 'نامي' : '${c.sleepMinutesLeft} د',
                c.sleepAt == null ? Colors.white : const Color(0xFFFAEEDA),
                Colors.black87, () => _sleepDialog(context), height: 62),
          ]),
        ]),
      ),
    );
  }

  void _sleepDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        Widget opt(String t, Duration? d) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: SizedBox(
                width: double.infinity,
                height: 64,
                child: FilledButton(
                  onPressed: () {
                    Ctl.I.setSleep(d);
                    Navigator.pop(ctx);
                  },
                  child: Text(t, style: const TextStyle(fontSize: 24)),
                ),
              ),
            );
        return AlertDialog(
          title: const Text('اقفل الراديو بعد', style: TextStyle(fontSize: 26)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            opt('نص ساعة', const Duration(minutes: 30)),
            opt('ساعة', const Duration(hours: 1)),
            opt('ساعتين', const Duration(hours: 2)),
            opt('إلغاء', null),
          ]),
        );
      },
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).textTheme.bodySmall;
    return Scaffold(
      appBar: AppBar(title: const Text('عن التطبيق')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/logo.png',
                width: 220,
                errorBuilder: (_, __, ___) => const Icon(Icons.church, size: 90)),
            const SizedBox(height: 8),
            Text('تطبيق شخصي غير رسمي', style: muted),
            const SizedBox(height: 20),
            const Text('Mina Monir',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('A/C Chief Specialist — Egypt Air EGME'),
            const SizedBox(height: 6),
            const Text('📞 01223275779'),
            const SizedBox(height: 18),
            Text('الإصدار 1.0.0', style: muted),
            const SizedBox(height: 4),
            Text('© جميع الحقوق محفوظة — Mina Monir', style: muted),
          ]),
        ),
      ),
    );
  }
}
