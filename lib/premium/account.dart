import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/fit_state.dart';
import 'premium.dart';

/// Google akkaunt orqali kirish. Ism va rasm profilga avtomatik qo'yiladi.
/// Eslatma: Google Cloud Console da Android OAuth client (paket nomi + SHA-1) yaratilgan bo'lishi kerak.
class AccountState extends ChangeNotifier {
  AccountState._();
  static final AccountState I = AccountState._();

  final GoogleSignIn _g = GoogleSignIn(scopes: const ['email']);
  String? email;
  String? error;
  bool busy = false;

  bool get signedIn => email != null;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    email = p.getString('acc_email');
    notifyListeners();
  }

  Future<void> signIn() async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      final a = await _g.signIn();
      if (a != null) {
        email = a.email;
        final p = await SharedPreferences.getInstance();
        await p.setString('acc_email', a.email);
        final name = a.displayName;
        if (name != null && name.trim().isNotEmpty) fit.updateProfile(name: name);
        final url = a.photoUrl;
        if (url != null) {
          final bytes = await _download(url);
          if (bytes != null) fit.setProfilePhoto(bytes);
        }
      }
    } catch (e) {
      error = 'Kirishda xatolik: $e';
    }
    busy = false;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _g.signOut();
    } catch (_) {}
    email = null;
    final p = await SharedPreferences.getInstance();
    await p.remove('acc_email');
    notifyListeners();
  }

  Future<Uint8List?> _download(String url) async {
    try {
      final c = HttpClient();
      final r = await (await c.getUrl(Uri.parse(url))).close();
      final b = await r.fold<List<int>>([], (a, d) => a..addAll(d));
      c.close();
      return Uint8List.fromList(b);
    } catch (_) {
      return null;
    }
  }
}

/// Profil ekranida ko'rinadigan kartochka: Google kirish + Premium holati.
class AccountCard extends StatelessWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([AccountState.I, PremiumState.I]),
      builder: (context, _) {
        final a = AccountState.I, p = PremiumState.I;
        final cs = Theme.of(context).colorScheme;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Card(
            elevation: 0,
            color: cs.surfaceContainerHighest.withValues(alpha: .5),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(a.signedIn ? Icons.verified_user : Icons.account_circle_outlined),
                  const SizedBox(width: 10),
                  Expanded(child: Text(a.signedIn ? a.email! : 'Google akkaunt ulanmagan')),
                  if (a.busy)
                    const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  else
                    TextButton(
                      onPressed: a.signedIn ? a.signOut : a.signIn,
                      child: Text(a.signedIn ? 'Chiqish' : 'Google bilan kirish'),
                    ),
                ]),
                if (a.error != null)
                  Text(a.error!, style: TextStyle(color: cs.error, fontSize: 12)),
                if (kPremiumSystemEnabled) ...[
                  const Divider(),
                  Row(children: [
                    Icon(Icons.workspace_premium, color: p.isPremium ? Colors.amber : null),
                    const SizedBox(width: 10),
                    Expanded(child: Text(p.isPremium ? 'Premium faol' : 'Bepul reja')),
                    if (!p.isPremium)
                      TextButton(onPressed: () => _promoDialog(context), child: const Text('Promokod')),
                  ]),
                ],
              ]),
            ),
          ),
        );
      },
    );
  }

  Future<void> _promoDialog(BuildContext context) async {
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Promokod'),
        content: TextField(controller: c, textCapitalization: TextCapitalization.characters),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bekor')),
          FilledButton(
            onPressed: () async => Navigator.pop(context, await PremiumState.I.redeem(c.text)),
            child: const Text('Faollashtirish'),
          ),
        ],
      ),
    );
    if (ok == false && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Promokod noto\'g\'ri')));
    }
  }
}
