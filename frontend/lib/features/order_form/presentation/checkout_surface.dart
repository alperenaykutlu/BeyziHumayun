import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/splash_colors.dart';

Future<void> checkoutInfo(BuildContext context, String title, String message) =>
    showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (sheet) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(title, style: Theme.of(sheet).textTheme.titleLarge),
                      const SizedBox(height: 16),
                      Text(message),
                      const SizedBox(height: 16),
                      FilledButton(
                          onPressed: () => Navigator.pop(sheet),
                          child: const Text('Kapat'))
                    ]))));

class CheckoutSurface extends StatelessWidget {
  const CheckoutSurface(
      {required this.title,
      required this.step,
      required this.child,
      required this.action,
      required this.onAction,
      super.key});
  final String title, step, action;
  final Widget child;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 880;
    final theme = ThemeData.light().copyWith(
        colorScheme: ColorScheme.fromSeed(seedColor: SplashColors.burgundy)
            .copyWith(
                primary: SplashColors.burgundy,
                surface: const Color(0xfffffaf0)),
        cardTheme: const CardThemeData(
            color: Color(0xfffffaf0), surfaceTintColor: Colors.transparent));
    return Theme(
        data: theme,
        child: Scaffold(
            backgroundColor: SplashColors.eggCream,
            appBar: AppBar(
                backgroundColor: SplashColors.eggCream,
                foregroundColor: SplashColors.outlineBrown,
                systemOverlayStyle: SystemUiOverlayStyle.dark,
                centerTitle: true,
                title: Column(children: [
                  Text(title),
                  Container(width: 48, height: 3, color: SplashColors.gold)
                ]),
                actions: [
                  Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Center(child: Text(step)))
                ]),
            body: SafeArea(
                child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.all(16),
                    child: Center(
                        child: ConstrainedBox(
                            constraints:
                                BoxConstraints(maxWidth: wide ? 1000 : 520),
                            child: child)))),
            bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
                ? null
                : SafeArea(
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                            heightFactor: 1,
                            child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 520),
                                child: SizedBox(
                                    height: 52,
                                    width: double.infinity,
                                    child: FilledButton(
                                        onPressed: onAction,
                                        child: Text(action)))))))));
  }
}

class PaymentPreview extends StatefulWidget {
  const PaymentPreview({required this.amount, super.key});
  final int amount;
  @override
  State<PaymentPreview> createState() => _PaymentState();
}

class _PaymentState extends State<PaymentPreview> {
  bool receipt = true, attempted = false;
  void providerPanel() => checkoutInfo(context, 'Kart Ekle',
      'Kart bilgileri PayTR’nin güvenli ekranında girilir. Bu önizleme için ödeme oturumu açılmamıştır.');
  @override
  Widget build(BuildContext context) => CheckoutSurface(
      title: 'Ödeme',
      step: 'Adım 2/2',
      action: 'Ödemeyi Tamamla: ₺${widget.amount}',
      onAction: () => setState(() => attempted = true),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Ödeme yöntemini seç',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Card(
            child: ExpansionTile(
                initiallyExpanded: true,
                leading: const Icon(Icons.credit_card),
                title: const Text('Kredi / Banka Kartı'),
                children: [
              ListTile(
                  title: const Text('Örnek kayıtlı kart'),
                  trailing: TextButton(
                      onPressed: providerPanel,
                      child: const Text('Kart Ekle +'))),
              Padding(
                  padding: const EdgeInsets.all(16),
                  child: AspectRatio(
                      aspectRatio: 1.75,
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: SplashColors.background),
                          child: const Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Kredi Kartı',
                                        style: TextStyle(color: Colors.white)),
                                    Icon(Icons.contactless,
                                        color: SplashColors.goldLight),
                                    Text('ÖRNEK KART\n•••• •••• •••• 4289',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold))
                                  ])))))
            ])),
        CheckboxListTile(
            title: const Text('Makbuzu e-posta adresime gönder'),
            value: receipt,
            onChanged: (v) => setState(() => receipt = v ?? true)),
        const Text('Önizleme · Kart işlemleri PayTR üzerinden yürütülür.'),
        if (attempted)
          Semantics(
              liveRegion: true,
              child: Card(
                  child: ListTile(
                      leading: Icon(Icons.info_outline),
                      title: Text('Ödeme başlatılamadı'),
                      subtitle: Text(
                          'Ödeme hizmeti bu önizlemeye bağlı değil. Tahsilat yapılmadı.'))))
      ]));
}

