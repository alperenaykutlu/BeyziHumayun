import 'checkout_surface.dart';
import 'package:flutter/material.dart';


import '../../onboarding/data/onboarding_profile_store.dart';
import 'widgets/order_paper.dart';

enum _Example {
  free('Ücretsiz ödül', 0, 0),
  shipping('Kargolu ödül', 0, 40),
  paid('Ücretli oyuncak', 250, 40);

  const _Example(this.label, this.price, this.shippingFee);
  final String label;
  final int price, shippingFee;
  int get total => price + shippingFee;
}

class OrderFormPage extends StatefulWidget {
  const OrderFormPage({required this.slot, super.key});
  final int slot;
  @override
  State<OrderFormPage> createState() => _OrderFormState();
}

class _OrderFormState extends State<OrderFormPage> {
  static const labels = [
    'Ad soyad',
    'E-posta',
    'Telefon',
    'İl',
    'İlçe',
    'Mahalle',
    'Sokak / cadde',
    'Bina',
    'Kat',
    'Daire',
    'Posta kodu',
    'Tarif',
    'Not'
  ];
  final fields = {for (final label in labels) label: TextEditingController()};
  final form = GlobalKey<FormState>();
  _Example example = _Example.paid;
  bool? minor;
  bool parent = false,
      read = true,
      terms = false,
      stamp = false,
      success = false;
  String? error;
  bool marketing = false, editing = true;
  int qty = 1;
  // Local quote fixtures until the order service supplies authoritative amounts.
  int get subtotal =>
      example == _Example.paid ? const [250, 500, 750][qty - 1] : 0;
  int get amount =>
      example == _Example.paid ? const [290, 540, 790][qty - 1] : example.total;
  @override
  void initState() {
    super.initState();
    _loadAge();
  }

  Future<void> _loadAge() async {
    var needsParent = true;
    try {
      needsParent = (await OnboardingProfileStore().read()).age < 18;
    } catch (_) {}
    if (mounted) setState(() => minor = needsParent);
  }

  @override
  void dispose() {
    for (final c in fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _approval() async {
    final result = await showModalBottomSheet<bool>(
        context: context,
        showDragHandle: true,
        builder: (c) => SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Ebeveyn eşliğinde önizleme',
                      style: TextStyle(fontFamily: 'OrderSlab', fontSize: 20)),
                  const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Text(
                          'Bu örneği bir yetişkinle inceleyin. Örnek adresi kullanabilirsiniz. Gerçek sipariş için ebeveyn doğrulaması ayrıca gerekir.')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Birlikte önizlemeye devam et'))
                ]))));
    if (result == true && mounted) setState(() => parent = true);
  }

  void _sample() {
    const values = [
      'Deniz Örnek',
      'deniz@example.invalid',
      '0500 000 00 00',
      'Ankara',
      'Örnek İlçe',
      'Örnek Mahalle',
      'Oyuncak Sokak',
      '1',
      '1',
      '2',
      '06000',
      '',
      ''
    ];
    for (var i = 0; i < labels.length; i++) {
      fields[labels[i]]!.text = values[i];
    }
    setState(() => stamp = true);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (minor == null || (minor! && !parent)) {
      setState(() => error = 'Önce ebeveyn bölümünü tamamlayın.');
      return;
    }
    if (editing && !(form.currentState?.validate() ?? false)) {
      setState(() => error = 'Teslimat alanlarını kontrol edin.');
      return;
    }
    if (amount > 0 && !terms) {
      setState(() =>
          error = 'Ön bilgilendirmeyi okuyup ödeme yükümlülüğünü onaylayın.');
      return;
    }
    setState(() {
      error = null;
      editing = false;
    });
    if (amount == 0) {
      setState(() => success = true);
      return;
    }
    await Navigator.push<void>(context,
        MaterialPageRoute(builder: (_) => PaymentPreview(amount: amount)));
  }

  Widget checkbox(String title, bool value, ValueChanged<bool> change) =>
      CheckboxListTile(
          controlAffinity: ListTileControlAffinity.leading,
          shape: const CircleBorder(),
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          value: value,
          onChanged: (v) => change(v ?? false));
  @override
  Widget build(BuildContext context) {
    final reward = example != _Example.paid;
    final product = Card(
        child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Image.asset('rive/toys/bear.png',
                    width: MediaQuery.sizeOf(context).width < 360 ? 80 : 96,
                    height: 96),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(reward ? 'Ödül' : 'Satın Alma',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Text('Peluş ayı',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Oyuncak koleksiyonu · Yer ${widget.slot}'),
                      Text(reward ? 'ÜCRETSİZ' : '₺250')
                    ]))
              ]),
              if (reward)
                const Text('Adet: 1')
              else
                Row(children: [
                  IconButton(
                      tooltip: 'Adedi azalt',
                      onPressed: qty > 1 ? () => setState(() => qty--) : null,
                      icon: const Icon(Icons.remove)),
                  Text('$qty'),
                  IconButton(
                      tooltip: 'Adedi artır',
                      onPressed: qty < 3 ? () => setState(() => qty++) : null,
                      icon: const Icon(Icons.add))
                ]),
              const Divider(),
              const Text('Örnek sipariş türü'),
              Wrap(spacing: 6, children: [
                for (final item in _Example.values)
                  ChoiceChip(
                      label: Text(item.label),
                      selected: item == example,
                      onSelected: (_) => setState(() {
                            example = item;
                            qty = 1;
                            terms = false;
                          }))
              ])
            ])));
    final summary = Card(
        child: ExpansionTile(
            title: const Text('Sipariş Özeti'),
            subtitle: Text('Toplam ₺$amount'),
            children: [
          for (final row in [
            ('Ürün', '₺$subtotal'),
            ('Kargo', '₺${example.shippingFee}'),
            ('Ödül', reward ? 'Uygulandı' : '—'),
            ('Toplam', '₺$amount')
          ])
            ListTile(title: Text(row.$1), trailing: Text(row.$2))
        ]));
    final address = Card(
        child: Column(children: [
      ListTile(
          leading: const Icon(Icons.local_shipping_outlined),
          title: const Text('Teslimat Adresi'),
          subtitle: Text(editing
              ? 'Alıcı ve adres bilgileri'
              : '${fields['Sokak / cadde']!.text}, ${fields['İlçe']!.text} / ${fields['İl']!.text}'),
          trailing: Icon(editing ? Icons.expand_less : Icons.edit_outlined),
          onTap: () {
            if (!editing || (form.currentState?.validate() ?? false)) {
              setState(() => editing = !editing);
            }
          }),
      if (editing)
        Padding(
            padding: const EdgeInsets.all(12),
            child: Form(
                key: form,
                child: Column(children: [
                  ActionChip(
                      label: Text(stamp
                          ? 'Örnek ev adresi seçildi'
                          : 'Örnek ev adresini kullan'),
                      onPressed: _sample),
                  for (final label in labels)
                    DeliveryField(label, fields[label]!,
                        optional: labels.indexOf(label) >= 8,
                        last: label == 'Not'),
                  TextButton(
                      onPressed: () {
                        if (form.currentState!.validate()) {
                          FocusScope.of(context).unfocus();
                          setState(() => editing = false);
                        }
                      },
                      child: const Text('Adresi tamamla'))
                ])))
    ]));
    final delivery = Column(children: [
      if (minor != false)
        Card(
            color: const Color(0xff243452),
            child: ListTile(
                leading: const Icon(Icons.shield, color: Colors.white),
                title: Text(
                    parent
                        ? 'Ebeveyn eşliğinde önizleme'
                        : 'Ebeveyn onayı gerekli',
                    style: const TextStyle(color: Colors.white)),
                trailing: TextButton(
                    onPressed: minor == null ? null : _approval,
                    child: const Text('İncele',
                        style: TextStyle(color: Colors.white))))),
      Card(
          child: ListTile(
              leading: const Icon(Icons.card_giftcard),
              title: Text(reward ? 'Ödül Hakkı Uygulandı' : 'Kupon / Ödül'),
              subtitle: Text(reward
                  ? '100 yumurta ödülü · Örnek'
                  : 'Uygulanmış kupon yok'),
              trailing: reward ? const Icon(Icons.lock_outline) : null)),
      if (minor == false || parent) address,
      checkbox('Sipariş bilgilendirmelerini e-postama gönder', read,
          (v) => setState(() => read = v)),
      if (amount > 0) ...[
        TextButton(
            onPressed: () => checkoutInfo(context, 'Ön Bilgilendirme Formu',
                'Örnek ürün ₺$subtotal, kargo ₺${example.shippingFee}, toplam ₺$amount. Bu önizlemede tahsilat yapılmaz.'),
            child: const Text('Ön Bilgilendirme Formu')),
        checkbox('Ön bilgilendirmeyi ve ödeme yükümlülüğünü onaylıyorum.',
            terms, (v) => setState(() => terms = v))
      ],
      checkbox('Kampanya iletisi almak istiyorum (isteğe bağlı)', marketing,
          (v) => setState(() => marketing = v)),
      TextButton(
          onPressed: () => checkoutInfo(context, 'Aydınlatma Metni',
              'Bu önizlemede örnek bilgiler kullanın. Form verileri yalnızca ekran açıkken bellekte tutulur.'),
          child: const Text('Aydınlatma Metni’ni oku')),
      if (error != null)
        Semantics(
            liveRegion: true,
            child: ListTile(
                leading: const Icon(Icons.error_outline), title: Text(error!)))
    ]);
    return CheckoutSurface(
        title: 'Sipariş',
        step: amount == 0 ? 'Adım 1/1' : 'Adım 1/2',
        action: success
            ? 'Vitrine dön'
            : amount == 0
                ? 'Ödülümü Gönder'
                : 'Ödemeye Geç: ₺$amount',
        onAction: success ? () => Navigator.pop(context) : _submit,
        child: success
            ? const Card(
                child: ListTile(
                    leading: Icon(Icons.card_giftcard),
                    title: Text('Ödül önizlemesi tamamlandı'),
                    subtitle: Text('Gerçek sipariş oluşturulmadı.')))
            : LayoutBuilder(
                builder: (context, box) => box.maxWidth >= 800
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                            Expanded(
                                child: Column(children: [product, summary])),
                            const SizedBox(width: 16),
                            Expanded(child: delivery)
                          ])
                    : Column(children: [product, summary, delivery])));
  }
}

