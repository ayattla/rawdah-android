import 'package:flutter/material.dart';

import 'package:rawdah/core/content/names.dart';
import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/core/state/app_state.dart';
import 'package:rawdah/features/competition/data/online_service.dart';

/// انضمام مباشر للمنافسة أون لاين بدون موافقة ولي الأمر.
/// اللقب من قائمتين معتمدتين فقط، ولا محادثة ولا بيانات شخصية.
Future<bool> openJoinOnline(BuildContext context) async {
  final st = AppScope.read(context);
  final c = st.current;
  if (c == null) return false;
  var na = c.nickReady ? c.nickA : c.id.hashCode.abs() % kNickFirst.length;
  var nb = c.nickReady ? c.nickB : (c.id.hashCode.abs() ~/ 16) % kNickSecond.length;
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      var busy = false;
      String? err;
      return StatefulBuilder(builder: (ctx, set) {
        Widget pick(List<String> o, int sel, ValueChanged<int> f) => Wrap(spacing: 6, runSpacing: 6, children: [
              for (var i = 0; i < o.length; i++) ChoiceChip(label: Text(o[i]), selected: i == sel, onSelected: busy ? null : (_) => set(() => f(i))),
            ]);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                const Text('اختر لقبك للمنافسة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('يظهر في الترتيب لقبك ورمزك ونقاطك فقط. لا محادثة ولا رسائل.', style: TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 10),
                Text(composeNick(na, nb), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: RC.coral)),
                const SizedBox(height: 8),
                pick(kNickFirst, na, (i) => na = i),
                const SizedBox(height: 8),
                pick(kNickSecond, nb, (i) => nb = i),
                if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: RC.coral))),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: busy ? 'لحظة...' : 'انضم للمنافسة',
                  icon: Icons.emoji_events_rounded,
                  color: RC.coral,
                  onTap: busy
                      ? null
                      : () async {
                          set(() {
                            busy = true;
                            err = null;
                          });
                          c.nickA = na;
                          c.nickB = nb;
                          c.nick = composeNick(na, nb);
                          final res = await Online.instance.join(st, c);
                          if (!ctx.mounted) return;
                          if (res == null) {
                            Navigator.of(ctx).pop(true);
                          } else {
                            set(() {
                              busy = false;
                              err = res;
                            });
                          }
                        },
                ),
              ]),
            ),
          ),
        );
      });
    },
  );
  return ok ?? false;
}

/// زر يظهر مكان رسالة "اطلب من والديك".
class JoinOnlineButton extends StatelessWidget {
  final VoidCallback? onJoined;
  const JoinOnlineButton({super.key, this.onJoined});

  @override
  Widget build(BuildContext context) => PrimaryButton(
        label: 'فعل المنافسة واختر لقبك',
        icon: Icons.public_rounded,
        color: RC.coral,
        onTap: () async {
          if (await openJoinOnline(context)) onJoined?.call();
        },
      );
}
