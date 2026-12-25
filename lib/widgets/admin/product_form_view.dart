import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../favorites/favorite_card.dart';
import '../home/gold_threads.dart';
import '../home/home_controls.dart';
import '../home/home_models.dart';
import '../home/home_motion.dart';
import '../home/script_text.dart';
import '../login/luxe_theme.dart';
import '../shop/catalog_data.dart';
import '../shop/luxe_chip.dart';
import '../shop/luxe_input.dart';
import '../shop/luxe_page.dart';
import '../shop/money.dart';

/// Form to add a product, or to change [product]. The card of the shop is
/// drawn at the end while the manager writes.
class ProductFormView extends StatefulWidget {
  const ProductFormView({
    super.key,
    required this.onPickPhoto,
    required this.onSave,
    required this.onBack,
    required this.discountText,
    required this.shadeOf,
    this.product,
  });

  final HomeProduct? product;

  /// Opens the gallery of the device; null when nothing is chosen.
  final Future<Uint8List?> Function() onPickPhoto;

  /// Throws when the product cannot be saved.
  final Future<void> Function(HomeProduct product, Uint8List? photo) onSave;
  final VoidCallback onBack;

  /// `-30%` for two prices in cents.
  final String? Function(int cents, int? oldCents) discountText;
  final HomeShade? Function(List<ProductColor> colors) shadeOf;

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  late final HomeProduct? _first = widget.product;
  late final TextEditingController _name =
      TextEditingController(text: _first?.name);
  late final TextEditingController _price =
      TextEditingController(text: _number(_first?.price));
  late final TextEditingController _oldPrice =
      TextEditingController(text: _number(_first?.oldPrice));
  late final TextEditingController _description =
      TextEditingController(text: _first?.description);

  late String _category = _first?.category ?? shopCategories.first.name;
  late String? _badge = _first?.badge;
  late bool _featured = _first?.featured ?? false;
  late final Set<String> _styles = <String>{...?_first?.styles};
  late final Set<String> _sizes = <String>{...?_first?.sizes};
  late final Set<String> _colors = <String>{
    for (final ProductColor color in _first?.colors ?? const <ProductColor>[])
      color.name,
  };

  Uint8List? _photo;
  ImageProvider? _newImage;
  bool _saving = false;
  String? _error;

  static String _number(String? price) => price?.replaceAll(currency, '') ?? '';

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _oldPrice.dispose();
    _description.dispose();
    super.dispose();
  }

  ImageProvider? get _image => _newImage ?? _first?.image;

  /// Sizes that make sense for the chosen category.
  List<String> get _sizeChoices => switch (_category) {
        'Dresses' || 'Tops' || 'Pants' => clothesSizes,
        'Shoes' => shoeSizes,
        _ => const <String>[],
      };

  List<String> get _styleChoices => shopCategories
      .firstWhere(
        (ShopCategory category) => category.name == _category,
        orElse: () => shopCategories.first,
      )
      .styles;

  void _chooseCategory(String name) => setState(() {
        _category = name;
        _styles.retainAll(_styleChoices);
        _sizes.retainAll(_sizeChoices);
      });

  void _toggle(Set<String> chosen, String value) => setState(() {
        if (!chosen.remove(value)) chosen.add(value);
      });

  Future<void> _pick() async {
    try {
      final Uint8List? photo = await widget.onPickPhoto();
      if (photo == null || !mounted) return;
      setState(() {
        _photo = photo;
        _newImage = MemoryImage(photo);
        _error = null;
      });
    } on PlatformException {
      if (mounted) setState(() => _error = 'The gallery could not be opened');
    }
  }

  String? _checkPrice(String? text) {
    final int? cents = parseCents(text ?? '');
    return cents == null || cents == 0 ? 'Write a price, like 69.99' : null;
  }

  String? _checkOldPrice(String? text) {
    if (text == null || text.trim().isEmpty) return null;
    final int? old = parseCents(text);
    if (old == null) return 'Write a price, like 99.99';
    final int? now = parseCents(_price.text);
    return now != null && old <= now ? 'Must be more than the price' : null;
  }

  /// The product as it is written now.
  HomeProduct _build(ImageProvider image) {
    final int cents = parseCents(_price.text) ?? 0;
    final int? old = parseCents(_oldPrice.text);
    final int? oldCents = old != null && old > cents ? old : null;
    final String description = _description.text.trim();
    // In the order of the lists, whatever the order of the taps.
    final List<ProductColor> colors = productColors
        .where((ProductColor color) => _colors.contains(color.name))
        .toList(growable: false);
    return HomeProduct(
      id: _first?.id ?? 'p${DateTime.now().microsecondsSinceEpoch}',
      name: _name.text.trim(),
      category: _category,
      price: formatCents(cents),
      oldPrice: oldCents == null ? null : formatCents(oldCents),
      discount: widget.discountText(cents, oldCents),
      rating: _first?.rating,
      badge: _badge,
      shade: widget.shadeOf(colors),
      image: image,
      photos: _photo == null
          ? _first?.photos ?? const <ProductPhoto>[]
          : const <ProductPhoto>[],
      description: description.isEmpty ? null : description,
      styles: _styleChoices.where(_styles.contains).toSet(),
      sizes: _sizeChoices.where(_sizes.contains).toList(growable: false),
      colors: colors,
      featured: _featured,
    );
  }

  Future<void> _save() async {
    if (_saving) return;
    final ImageProvider? image = _image;
    final bool valid = _form.currentState!.validate();
    if (image == null) {
      setState(() => _error = 'Add a photo of the product');
      return;
    }
    if (!valid) {
      setState(() => _error = 'Check the fields in red');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_build(image), _photo);
    } catch (error) {
      debugPrint('Product not saved: $error');
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'The product was not saved. Try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => LuxePage(
        assets: const <String>[],
        bottomSpace: 92,
        resizes: true,
        content: _buildContent,
        bottom: (BuildContext context, LuxePageState page) {
          final HomeScale s = HomeScale.of(context);
          return Center(
            heightFactor: 1,
            child: GoldButton(
              label: _saving ? 'Saving...' : 'Save Product',
              leading: Icons.check_rounded,
              semanticLabel: 'Save the product',
              width: s(250),
              height: s(50),
              onTap: _save,
            ),
          );
        },
      );

  Widget _buildContent(BuildContext context, LuxePageState page) {
    final HomeScale s = HomeScale.of(context);
    final String? error = _error;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: s(16)),
      child: Form(
        key: _form,
        child: Column(
          children: <Widget>[
            _buildTop(s, page),
            SizedBox(height: s(10)),
            _buildPhoto(s),
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              child: error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: EdgeInsets.only(top: s(10)),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          textAlign: TextAlign.center,
                          style: LuxeText.body(s(13), color: LuxeColors.error),
                        ),
                      ),
                    ),
            ),
            SizedBox(height: s(14)),
            _card(s, 0, _buildFields(s)),
            SizedBox(height: s(14)),
            _card(s, 100, _buildChoices(s)),
            GoldFlourish(height: s(44)),
            if (_image != null) _buildPreview(s),
          ],
        ),
      ),
    );
  }

  Widget _card(HomeScale s, int delay, Widget child) => ScrollReveal(
        delay: delay,
        builder: (BuildContext context, Animation<double> reveal) =>
            StitchedCard(
          progress: reveal,
          radius: s(22),
          shadow: true,
          child: Padding(
            padding: EdgeInsets.fromLTRB(s(14), s(14), s(14), s(16)),
            child: child,
          ),
        ),
      );

  Widget _buildTop(HomeScale s, LuxePageState page) => SizedBox(
        height: s(64),
        child: Row(
          children: <Widget>[
            CreamButton(
              onTap: widget.onBack,
              semanticLabel: 'Back',
              width: s(38),
              height: s(38),
              child: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: s(18),
                color: LuxeColors.icon,
              ),
            ),
            SizedBox(width: s(10)),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: ScriptReveal(
                  text: _first == null ? 'New Product' : 'Edit Product',
                  size: s(36),
                  progress: page.step(.08, .7, Curves.easeInOutSine),
                  shimmer: true,
                ),
              ),
            ),
            SizedBox(width: s(44)),
          ],
        ),
      );

  Widget _buildPhoto(HomeScale s) {
    final ImageProvider? image = _image;
    return ScrollReveal(
      builder: (BuildContext context, Animation<double> reveal) => LuxeTilt(
        radius: s(22),
        maxTilt: .04,
        semanticLabel: image == null ? 'Add a photo' : 'Change the photo',
        onTap: _pick,
        builder: (BuildContext context, Animation<double> hover) =>
            StitchedCard(
          progress: reveal,
          radius: s(22),
          stitches: true,
          child: SizedBox(
            width: double.infinity,
            height: s(210),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              child: image == null
                  ? Column(
                      key: const ValueKey<String>('empty'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.add_photo_alternate_outlined,
                          size: s(44),
                          color: LuxeColors.gold,
                        ),
                        SizedBox(height: s(8)),
                        Text('Add a photo', style: LuxeText.body(s(14))),
                        SizedBox(height: s(3)),
                        Text(
                          'The upper part is shown on the cards.',
                          style: LuxeText.body(s(11), color: LuxeColors.hint),
                        ),
                      ],
                    )
                  : Stack(
                      key: ValueKey<ImageProvider>(image),
                      fit: StackFit.expand,
                      children: <Widget>[
                        ShimmerImage(
                          image: image,
                          alignment: Alignment.topCenter,
                        ),
                        Align(
                          alignment: const Alignment(.94, .9),
                          child: DecoratedBox(
                            decoration: const ShapeDecoration(
                              shape: StadiumBorder(),
                              color: Color(0xE6FFF3E6),
                            ),
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: s(12),
                                vertical: s(6),
                              ),
                              child: Text(
                                'Change photo',
                                style: LuxeText.body(s(12)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFields(HomeScale s) {
    // The preview follows every letter.
    void refresh(String _) => setState(() {});
    final List<TextInputFormatter> prices = <TextInputFormatter>[
      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
      LengthLimitingTextInputFormatter(10),
    ];
    const TextInputType number = TextInputType.numberWithOptions(decimal: true);
    return Column(
      children: <Widget>[
        LuxeInput(
          label: 'Name',
          controller: _name,
          hint: 'Elegant Dress',
          maxLength: 40,
          textInputAction: TextInputAction.next,
          onChanged: refresh,
          validator: (String? value) => value == null || value.trim().isEmpty
              ? 'Write the name of the product'
              : null,
        ),
        SizedBox(height: s(12)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: LuxeInput(
                label: 'Price ($currency)',
                controller: _price,
                hint: '69.99',
                keyboardType: number,
                inputFormatters: prices,
                textInputAction: TextInputAction.next,
                onChanged: refresh,
                validator: _checkPrice,
              ),
            ),
            SizedBox(width: s(10)),
            Expanded(
              child: LuxeInput(
                label: 'Before discount',
                controller: _oldPrice,
                hint: 'Optional',
                keyboardType: number,
                inputFormatters: prices,
                textInputAction: TextInputAction.next,
                onChanged: refresh,
                validator: _checkOldPrice,
              ),
            ),
          ],
        ),
        SizedBox(height: s(12)),
        LuxeInput(
          label: 'Description',
          controller: _description,
          hint: 'Optional',
          lines: 3,
          maxLength: 300,
          keyboardType: TextInputType.multiline,
        ),
      ],
    );
  }

  Widget _buildChoices(HomeScale s) {
    Widget group(String title, List<Widget> chips) => Padding(
          padding: EdgeInsets.only(bottom: s(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: LuxeText.body(s(12.5))),
              SizedBox(height: s(7)),
              Wrap(spacing: s(8), runSpacing: s(8), children: chips),
            ],
          ),
        );
    Widget chip(String label, bool selected, VoidCallback onTap) => SizedBox(
          height: s(32),
          child: LuxeChip(label: label, selected: selected, onTap: onTap),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        group('Category', <Widget>[
          for (final ShopCategory category in shopCategories)
            chip(
              category.name,
              category.name == _category,
              () => _chooseCategory(category.name),
            ),
        ]),
        group('Styles', <Widget>[
          for (final String style in _styleChoices)
            chip(style, _styles.contains(style), () => _toggle(_styles, style)),
        ]),
        if (_sizeChoices.isNotEmpty)
          group('Sizes', <Widget>[
            for (final String size in _sizeChoices)
              chip(size, _sizes.contains(size), () => _toggle(_sizes, size)),
          ]),
        group('Colors', <Widget>[
          for (final ProductColor color in productColors)
            _ColorChip(
              color: color,
              selected: _colors.contains(color.name),
              onTap: () => _toggle(_colors, color.name),
            ),
        ]),
        group('Badge', <Widget>[
          for (final String? badge in const <String?>[null, 'New', 'Bestseller'])
            chip(
              badge ?? 'None',
              badge == _badge,
              () => setState(() => _badge = badge),
            ),
        ]),
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'Show in the featured collection of Home',
                style: LuxeText.body(s(12.5)),
              ),
            ),
            Switch(
              value: _featured,
              activeTrackColor: LuxeColors.buttonMid,
              inactiveTrackColor: LuxeColors.fieldBottom,
              thumbColor: const WidgetStatePropertyAll<Color>(
                LuxeColors.goldWhite,
              ),
              trackOutlineColor:
                  const WidgetStatePropertyAll<Color>(LuxeColors.gold),
              onChanged: (bool value) => setState(() => _featured = value),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreview(HomeScale s) {
    final HomeProduct product = _build(_image!);
    return Column(
      children: <Widget>[
        ScrollReveal(
          builder: (BuildContext context, Animation<double> reveal) =>
              WrittenOnReveal(
            text: 'In your store',
            size: s(28),
            reveal: reveal,
          ),
        ),
        SizedBox(height: s(6)),
        ExcludeSemantics(
          child: IgnorePointer(
            child: SizedBox(
              width: s(175),
              child: FavoriteCard(
                product: product,
                height: s(224),
                delay: 0,
                favorite: false,
                onTap: () {},
                onHeart: () {},
                onAddToCart: (_, __) {},
              ),
            ),
          ),
        ),
        SizedBox(height: s(10)),
      ],
    );
  }
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ProductColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final HomeScale s = HomeScale.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: color.name,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          height: s(32),
          padding: EdgeInsets.symmetric(horizontal: s(9)),
          decoration: ShapeDecoration(
            shape: StadiumBorder(
              side: BorderSide(
                color: selected ? LuxeColors.goldDeep : LuxeColors.gold,
                width: selected ? 1.8 : 1,
              ),
            ),
            color: selected ? const Color(0xFFFFE9C9) : const Color(0xFFFFF6EE),
          ),
          child: ExcludeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: s(17),
                  height: s(17),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.color,
                    border: Border.all(color: const Color(0x80C58B46)),
                  ),
                ),
                SizedBox(width: s(6)),
                Text(color.name, style: LuxeText.body(s(11.5))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
