import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../state/fit_state.dart';

// ============================================================
//  PREMIUM TIZIMI  —  ASOSIY KALIT
//  true  = premium tizimi YOQILGAN (45% funksiya qulflangan)
//  false = o'chirilgan, hamma funksiya hammaga ochiq
//  Build vaqtida ham o'zgartirish mumkin:
//    flutter build apk --dart-define=PREMIUM_SYSTEM=false
// ============================================================
const bool kPremiumSystemEnabled =
    bool.fromEnvironment('PREMIUM_SYSTEM', defaultValue: true);

/// Qulflanadigan bo'limlar (app_shell dagi route nomlari). 13 / 29 ≈ 45%.
/// Biror bo'limni ochmoqchi bo'lsangiz, shu ro'yxatdan o'chiring.
const Set<String> kPremiumRoutes = {
  'ai-plan',
  'nutrition',
  'recovery',
  'routes',
  'health',
  'compare',
  'timeline',
  'moments',
  'awards',
  'passes',
  'places',
  'measures',
  'tools',
};

/// make_promo.py dagi SALT bilan bir xil bo'lishi shart. O'zgartirsangiz, hashlarni qayta yarating.
const String kPromoSalt = 'gm-salt-7f3a91';

/// Promokodlarning SHA-256 hashlari (kodlarning o'zi ilovada saqlanmaydi).
const Set<String> kPromoHashes = {
  'be1308fd6ea77d8832672292c4e5b38ca53a45b78fd1c20081c2e41b3a262965',
  'a6a91a768e6a84a797d5ebf1f2e65d9701b7e00b4e4712bea9069cf30b6dc4f6',
  'f8d83a6d4c6674e702cf97a5f57dda27783189afad4f09883598decd83a057a3',
  'c2adb9a7bd5f7514b959ab4bb1deb207abb6474c38aa4afca2ce65c0c36da7a6',
  'aeb4a97ee1092488318da5b2daa397d9e665538c70cee4b45d6f42df771ae5e4',
  '3abdb70e852931b435327de469022a15612d5cfc81965b1e1d695da0bce3d29c',
  '805b25b15376534e69db468744889a741f9afe0d7d1f5e891518d94e33eed471',
  'ed53799f5fe6042c3527b5a21fa3eb7241ee872115989b4b0f75f6942f85a5ec',
  '8afd70583faf7d17729632e6e8a87936edf4e352f01efdf4eef2a7d1c38d90bc',
  'f34f384a4fb5b141c5e24a14750c99f9ef49112ddb5cd1be11c5e9bfc2d3cbb3',
  'eee49a22359152da3c05a46d3af9e4aa5953fb9429ec2db83248d52cd0cb9e2e',
  'a964f53a7a1cdea682a7f95e188fd6830ff2a57c15d4bceef8f53dc08af547a3',
  '60c192ba2cd4650e4e36ab3b86bc3b464392b7bc572e1ef81396c9bbae3ecf3e',
  '532ed9da0b59aae0c96d1b146589c4456a2559b461f25a91d9595767ae938fd3',
  'a2cb7cf2546ad71897c604ede62998e0bb7782c985423400d0a58e5adb932a19',
};

class PremiumState extends ChangeNotifier {
  PremiumState._();
  static final PremiumState I = PremiumState._();

  static const _key = 'premium_unlocked_v1';
  bool _unlocked = false;

  /// Premium tizimi o'chirilgan bo'lsa, hamma premium hisoblanadi.
  bool get isPremium => !kPremiumSystemEnabled || _unlocked;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _unlocked = p.getBool(_key) ?? false;
    notifyListeners();
  }

  static String _hash(String code) {
    final norm = code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
    return sha256.convert(utf8.encode('$kPromoSalt:$norm')).toString();
  }

  /// To'g'ri kod bo'lsa premium yoqiladi va true qaytadi.
  Future<bool> redeem(String code) async {
    if (!kPromoHashes.contains(_hash(code))) return false;
    _unlocked = true;
    final p = await SharedPreferences.getInstance();
    await p.setBool(_key, true);
    notifyListeners();
    return true;
  }

  /// Sinov uchun: premiumni qaytarish.
  Future<void> revoke() async {
    _unlocked = false;
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
    notifyListeners();
  }
}

/// Qulflangan bo'lim atrofiga o'raladi.
class PremiumGate extends StatelessWidget {
  const PremiumGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: PremiumState.I,
        builder: (_, __) => PremiumState.I.isPremium ? child : const PaywallScreen(),
      );
}

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});
  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final _c = TextEditingController();
  String? _err;
  bool _busy = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    final ok = await PremiumState.I.redeem(_c.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!ok) _err = 'Promokod noto\'g\'ri';
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.workspace_premium, size: 64, color: cs.primary),
              const SizedBox(height: 16),
              Text('Premium bo\'lim',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Bu funksiya faqat Premium foydalanuvchilar uchun. Promokodni kiriting.',
                  textAlign: TextAlign.center),
              const SizedBox(height: 20),
              TextField(
                controller: _c,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: 'Promokod',
                  errorText: _err,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: (_) => _apply(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _apply,
                  child: const Text('Faollashtirish'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: fit.goHome, child: const Text('Orqaga')),
            ]),
          ),
        ),
      ),
    );
  }
}
