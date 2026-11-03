import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../main_menu/presentation/providers/menu_providers.dart';
import '../main_menu/domain/menu_snapshot.dart';
import '../toys/presentation/toy_display_game.dart';
import '../../core/theme/splash_colors.dart';

typedef _Egg = ({
  String key,
  String name,
  String fact,
  String tale,
  String traits
});
const _eggs = <_Egg>[
  (
    key: 'ornitorenk',
    name: 'Ornitorenk',
    fact:
        'Avustralya’da yaşayan ornitorenk, yumurtlayan birkaç memeli türünden biridir. Su altında avının oluşturduğu elektrik sinyallerini gagasıyla algılar.',
    tale:
        'Irmak bekçisi ilk yumurtayı çakıllar arasında bulmuş. Kulağına götürdüğünde içinden suyun altındaki küçük canlıların tıkırtısı gelmiş.',
    traits: 'Akarsu sezgisi · Sessiz iz sürme'
  ),
  (
    key: 'dragon',
    name: 'Ejderha',
    fact:
        'Ejderha bir efsane yaratığıdır. Avrupa masallarında sık sık ateş ve korunan hazinelerle birlikte anlatılır.',
    tale:
        'Sarayın sönmüş ocağında tek bir köz kalmış. Usta onu maşayla kaldırınca közün içinde küçük bir kalbin attığını fark etmiş.',
    traits: 'Köz çekirdeği · Isıyı saklayan kabuk'
  ),
  (
    key: 'dragon2',
    name: 'Ejderha • Ocak Bekçisi',
    fact:
        'Bazı ejderha anlatılarında yaratığın görevi bir geçidi ya da hazineyi korumaktır. Bu edisyonun esini o bekçilik motifidir.',
    tale:
        'Ocak Bekçisi altın yerine son ateş kıvılcımını korur. Kışın bütün fenerler söndüğünde kabuğunu avucuna alan kişi ilk feneri yeniden yakabilir.',
    traits: 'Kıvılcım belleği · Gece nöbeti'
  ),
  (
    key: 'prex',
    name: 'Pterozor',
    fact:
        'Pterozorlar, dinozorlarla aynı çağda yaşamış uçan sürüngenlerdi. Kanat zarlarını ellerindeki çok uzun bir parmak destekliyordu.',
    tale:
        'Uçurumun kıyısındaki yumurtadan ince bir ıslık yükselirmiş. Yuvayı bulan denizciler yaklaşan rüzgârı bu sesten tanırmış.',
    traits: 'Rüzgâr duyusu · Süzülme'
  ),
  (
    key: 'trex',
    name: 'T-Rex',
    fact:
        'Tyrannosaurus rex, Geç Kretase döneminde Kuzey Amerika’da yaşamış iki ayaklı bir etçil dinozordu.',
    tale:
        'Taş ustası, rafın her gece neden titrediğini bir türlü anlayamamış. Meğer yumurtanın içindeki yavru rüyasında dev adımlarla yürüyormuş.',
    traits: 'Adım yankısı · Güçlü kabuk'
  ),
  (
    key: 'elephantbird',
    name: 'Fil Kuşu',
    fact:
        'Madagaskar’ın artık soyu tükenmiş fil kuşları uçamazdı. Bıraktıkları dev yumurtaların kabukları bugün de geçmişteki yaşamlarına dair izler taşır.',
    tale:
        'Adanın haritacısı bu ağır yumurtayı taşıyamayınca yanına oturmuş. Gün batarken kabuğun üzerindeki gölgelerde adanın kıyılarını görmüş.',
    traits: 'Ada hafızası · Ağır çekirdek'
  ),
  (
    key: 'anka',
    name: 'Anka',
    fact:
        'Anka, edebiyatımızda adı geçen efsanevi bir kuştur. Ateşten yeniden doğuş, bu tasarımda kullanılan feniks anlatısının motifidir.',
    tale:
        'Kül bahçesinde her sabah tek bir tüy parıldarmış. Bahçıvan tüyleri biriktirince aralarında gün ışığı kadar sıcak bir yumurta bulmuş.',
    traits: 'Kül koru · Yenilenme'
  ),
  (
    key: 'anka2',
    name: 'Anka • Şafak',
    fact:
        'Şafak, Güneş doğmadan önce gökyüzünün aydınlanmasıdır. Bu edisyon Anka’nın yenilenme temasını günün ilk ışığıyla birleştirir.',
    tale:
        'Sarayın saatleri durduğunda Şafak yumurtası yine vaktinde parlamış. O günden beri bekçiler sabah nöbetini onun ışığıyla devreder.',
    traits: 'Şafak ışığı · Zaman sezgisi'
  ),
  (
    key: 'ebabil',
    name: 'Ebabil',
    fact:
        'Bugün ebabil adı verilen kuşlar uzun kanatlarıyla çevik uçuşlar yapar. Uçan böcekleri havada yakalayarak beslenirler.',
    tale:
        'Kulenin üstünden geçen kanat sesleri kabukta birikirmiş. Yumurta akşam olunca günün son sürüsüne yuvanın yolunu fısıldarmış.',
    traits: 'Yön belleği · Çevik kanat'
  ),
  (
    key: 'ebabil2',
    name: 'Ebabil Yekta',
    fact:
        'Fîl Suresi’nde Allah’ın fil ordusunun planını boşa çıkardığı anlatılır. Sürü hâlinde gönderilen kuşlar ordunun üzerine pişmiş topraktan taşlar bırakır. Diyanet’in Kur’an Yolu tefsirinde “ebâbîl” kuşların topluluklar hâlinde gelişiyle açıklanır.',
    tale:
        'Bu anlatıdaki birlikte hareket edişten esinlenen Yekta’nın kabuğunda her kanat izi başka bir yöne bakar. Sarayın ışığı vurduğunda bütün izler tek bir göç yolu gibi birleşir.',
    traits: 'Yekta edisyonu · Sürü uyumu · Birleşen kanat izleri'
  ),
];

class EggMuseum extends ConsumerStatefulWidget {
  const EggMuseum({super.key});
  @override
  ConsumerState<EggMuseum> createState() => _MuseumState();
}

class _MuseumState extends ConsumerState<EggMuseum> {
  int selected = 0;
  late final game = ToyDisplayGame(
      asset: 'rive/egg_museum/build/egg_museum.riv',
      artboards: [for (final egg in _eggs) egg.key]);
  @override
  Widget build(BuildContext context) {
    final egg = _eggs[selected];
    final collection = ref.watch(menuCollectionProvider);
    final total = menuInt(collection, 'totalEggsBroken');
    game.paused = !TickerMode.valuesOf(context).enabled ||
        MediaQuery.disableAnimationsOf(context);
    return Scaffold(
        backgroundColor: SplashColors.bgDeep,
        appBar: AppBar(
            backgroundColor: SplashColors.bgDeep,
            foregroundColor: SplashColors.goldLight,
            title: const Text('Yumurta Koleksiyonum',
                style: TextStyle(fontFamily: 'serif'))),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(12), children: [
          Text('Sarayın yumurta hazinesi',
              style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 25,
                  color: SplashColors.goldLight)),
          Text(
              '10 vitrin · 7 tür${total == null ? '' : ' · $total kırılan yumurta'}',
              style: const TextStyle(color: SplashColors.eggCream)),
          const SizedBox(height: 12),
          DecoratedBox(
              decoration: const BoxDecoration(
                  image: DecorationImage(
                      image: AssetImage('assets/images/toys/cabinet.png'),
                      fit: BoxFit.fill)),
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 24, 14, 20),
                  child: AspectRatio(
                      aspectRatio: 590 / 286,
                      child: FittedBox(
                          child: SizedBox(
                              width: 590,
                              height: 286,
                              child: Stack(children: [
                                Positioned.fill(
                                    child: IgnorePointer(
                                        child: GameWidget(
                                            game: game, autofocus: false))),
                                for (var i = 0; i < _eggs.length; i++)
                                  Positioned(
                                      left: (i % 5) * 118.0,
                                      top: (i ~/ 5) * 143.0,
                                      width: 118,
                                      height: 143,
                                      child: Semantics(
                                          button: true,
                                          selected: selected == i,
                                          label: _eggs[i].name,
                                          child: GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () =>
                                                  setState(() => selected = i),
                                              child: Align(
                                                  alignment:
                                                      Alignment.bottomCenter,
                                                  child: Container(
                                                      margin:
                                                          const EdgeInsets.only(
                                                              bottom: 6),
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 2),
                                                      decoration: BoxDecoration(
                                                          color: selected == i
                                                              ? SplashColors
                                                                  .goldLight
                                                              : SplashColors
                                                                  .bgDeep,
                                                          borderRadius:
                                                              BorderRadius.circular(8)),
                                                      child: Text('${i + 1}'.padLeft(2, '0'), style: TextStyle(color: selected == i ? SplashColors.bgDeep : SplashColors.eggCream, fontWeight: FontWeight.bold)))))))
                              ])))))),
          const SizedBox(height: 12),
          Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: const Color(0xff431d24),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SplashColors.goldDark)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      IconButton(
                          tooltip: 'Önceki yumurta',
                          color: SplashColors.goldLight,
                          onPressed: () =>
                              setState(() => selected = (selected - 1) % 10),
                          icon: const Icon(Icons.chevron_left)),
                      Expanded(
                          child: Text(egg.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: SplashColors.goldLight,
                                  fontFamily: 'serif',
                                  fontSize: 22))),
                      IconButton(
                          tooltip: 'Sonraki yumurta',
                          color: SplashColors.goldLight,
                          onPressed: () =>
                              setState(() => selected = (selected + 1) % 10),
                          icon: const Icon(Icons.chevron_right))
                    ]),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      for (final art in [
                        egg.key,
                        if (const {'prex', 'trex', 'elephantbird'}
                            .contains(egg.key))
                          '${egg.key}2'
                      ])
                        Flexible(
                            child: InkWell(
                                onTap: () => showDialog<void>(
                                    context: context,
                                    builder: (context) => Dialog(
                                            child: Stack(children: [
                                          InteractiveViewer(
                                              child: Image.asset(
                                                  'assets/images/egg_gallery/$art.png',
                                                  semanticLabel: egg.name)),
                                          Positioned(
                                              right: 0,
                                              top: 0,
                                              child: CloseButton(
                                                  onPressed: () =>
                                                      Navigator.pop(context)))
                                        ]))),
                                child: Image.asset(
                                    'assets/images/egg_gallery/$art.png',
                                    height: 126,
                                    semanticLabel:
                                        '${egg.name} çizimini büyüt'))),
                    ]),
                    for (final section in [
                      ('Esin kaynağı', egg.fact),
                      ('Saraydaki hikâyesi', egg.tale),
                      ('Efsanevi özellikleri', egg.traits)
                    ]) ...[
                      const SizedBox(height: 12),
                      Text(section.$1,
                          style: const TextStyle(
                              color: SplashColors.goldLight,
                              fontWeight: FontWeight.bold)),
                      Text(section.$2,
                          style: const TextStyle(
                              color: SplashColors.eggCream, height: 1.5))
                    ],
                    if (selected == 9)
                      const Text(
                          'Kaynak: Kur’an Yolu, Fîl Suresi 1–5. ayetlerin tefsiri.',
                          style: TextStyle(color: SplashColors.textMuted))
                  ]))
        ])));
  }
}
