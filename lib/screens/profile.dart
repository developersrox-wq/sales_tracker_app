
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:isar/isar.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart';
import 'package:nepali_utils/nepali_utils.dart';
import 'package:provider/provider.dart';
import 'package:sales_tracker/db/models/schemas.dart';
import 'package:sales_tracker/providers/providers.dart';
import 'package:sales_tracker/screens/analysis_screen.dart';
import 'package:sales_tracker/screens/imageBase.dart';
import 'package:sales_tracker/screens/utility/Classes.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';
import 'package:sales_tracker/screens/home.dart' as Home;
import 'package:heroicons/heroicons.dart';


enum SelectOptionValues {
  all(LucideIcons.layers, "all"),
  month(LucideIcons.calendarCheck, "this_month"),
  year(LucideIcons.calendarRange, "this_year"),
  choose(LucideIcons.calendarPlus, "choose_date");

  final IconData icon;
  final String label;

  const SelectOptionValues(this.icon, this.label);
}

enum ProductActionList {
  delete(HeroIcons.trash, "delete");

  final dynamic icon;
  final String label;
  const ProductActionList(this.icon, this.label);
}

bool isSameDate(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String toNepaliDateString(DateTime date, Locale locale) {
  final bsDate = date.toNepaliDateTime();
  return NepaliDateFormat('MMMM d, y', locale.languageCode == 'ne' ? Language.nepali : Language.english).format(bsDate);
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> with AutomaticKeepAliveClientMixin {
  List<soldItem> _products = [];
  final int _pageSize = 10;
  final textStyle = TextStyle(fontFamily: 'Poppins', color: Colors.black45);
  late Isar isar;
  SelectOptionValues optionValue = SelectOptionValues.all;
  int _offset = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _mainLoading = false;
  Map<int, MappedCategory> _categories = {};
  final Set<int> expandedSold = {};
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  bool get wantKeepAlive => true;

  Future<void> loadMore(bool destroy) async {
    if (_loading || !_hasMore) return;

    setState(() => _loading = true);

    if (destroy) _products = [];

    var query = isar.soldItems.where();
    List<soldItem> newProducts = [];

    if (_endDate != null && _startDate != null) {
      newProducts = await query.createdAtBetween(
          _startDate!,
          _endDate!,
          includeLower: true,
          includeUpper: false
      ).sortByCreatedAtDesc()
          .offset(_offset)
          .limit(_pageSize)
          .findAll();
    } else {
      newProducts = await query.sortByCreatedAtDesc()
          .offset(_offset)
          .limit(_pageSize)
          .findAll();
    }

    setState(() {
        _products.addAll(newProducts);
        _offset += newProducts.length;
        _hasMore = newProducts.length == _pageSize;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    isar = Provider.of<Isar>(context, listen: false);
    final categoryList = Provider.of<List<Category>>(context, listen: false);
    _categories = {for (final c in categoryList) c.id: MappedCategory(id : c.id, products : c.products)};
    if (_categories.isNotEmpty) loadMore(false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Stack(
        children: [
          _buildIsarItems(),
        ]);
  }

  Widget _buildIsarItems() {
    return RefreshIndicator(
        color: CustomColor.headingColor,
        backgroundColor: CustomColor.scaffoldBackgroundColor,
        onRefresh: _refresh,
        child: ScrollConfiguration(
          behavior: Home.NoStretchScrollBehavior(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                        minHeight: constraints.maxHeight
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children : [
                        Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Row(
                            children: [
                              IconButton.filled(
                                style  : ButtonStyle(
                                 backgroundColor: WidgetStateProperty.all<Color>(CustomColor.activeButtonBackground)
                                ),
                                icon : Icon(
                                    LucideIcons.fileBarChart2,
                                  size: 20,
                                ),
                                onPressed: (){
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => AnalysisScreen()));
                                },
                              ),
                              const Spacer(),
                              PopupMenuButton<SelectOptionValues>(
                                color: Colors.white,
                                onSelected: _onSelectOptionValuesChanged,
                                itemBuilder: (context) =>
                                    SelectOptionValues.values.map((SelectOptionValues val) {
                                     Color color = val == optionValue ? CustomColor.headingColor : Colors.black45;
                                      return PopupMenuItem<SelectOptionValues>(
                                          value: val,
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Icon(val.icon, size: 20, color: color),
                                              const SizedBox(width: 6,),
                                              Text(val.label.tr(), style: TextStyle(
                                                color : color
                                              ),)
                                            ],
                                          ),
                                      );
                                    }).toList()
                                ,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 2
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                    horizontal: 14
                                  ),
                                  decoration : BoxDecoration(
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Colors.white,
                                        spreadRadius: 1,
                                        blurRadius: 1
                                      )
                                    ],
                                    color: CustomColor.headingColor,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                    child : Row(
                                  children: [
                                    Text(optionValue.label.tr().toUpperCase(), style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color : Colors.white
                                    ),),
                                    const SizedBox(width: 3.5,),
                                    Icon(Icons.horizontal_split_outlined, color: Colors.white),
                                  ],
                                )),
                              )]))
                        ,
                        (_products.isEmpty || _mainLoading)
                            ? SizedBox(height: constraints.maxHeight,
                            child: Center(child : _mainLoading ? LoadingAnimationWidget.threeArchedCircle(
                                color: CustomColor.headingColor,
                                size: 50
                             ) : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.info, size: 25, color: CustomColor.activeButtonBackground),
                            const SizedBox(width: 7),
                            Text(
                              'is_empty'.tr(),
                              style: TextStyle(
                                color: CustomColor.activeButtonBackground,
                                fontWeight: FontWeight.w500,
                                fontSize: 17,
                              ),
                            ),
                          ],
                        )))
                            : Column(
                          children: [
                            for (int i = 0; i < _products.length; i++)
                              _buildListItem(_products[i], i),
                            if (_hasMore)
                              Container(
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  child :
                              _loading
                                  ? const CircularProgressIndicator(color: CustomColor.headingColor)
                                  :
                              TextButton(
                                style: TextButton.styleFrom(
                                  backgroundColor: CustomColor.headingColor,
                                  foregroundColor : Colors.white,
                                  padding: EdgeInsets.symmetric(horizontal: 20)
                                ),
                                onPressed: () => loadMore(false),
                                child: Text("load_more".tr()),
                              )),
                          ],
                        )],
                    ),
                  ));
            },
          ),
        )
    );
  }

  Future<void> _refresh() async {
      if (_mainLoading) return;
      _offset = 0;
      _hasMore = true;
      setState(() {
        _mainLoading = true;
      });
      await loadMore(true);
      await Future.delayed(Duration(milliseconds: 100));
      setState(() {
        _mainLoading = false;
      });
    }

  Future<void> _onSelectOptionValuesChanged(SelectOptionValues value) async {
    if (value != SelectOptionValues.choose && value == optionValue) return;

    NepaliDateTime? startDate = DateTime.now().toNepaliDateTime(), endDate;

    switch (value) {
      case SelectOptionValues.year: {
          startDate = NepaliDateTime(startDate.year);
          endDate = NepaliDateTime(startDate.year + 1);
          break;
        }

      case SelectOptionValues.month: {
          int month = (startDate.month + 1) % 12;
          int year = startDate.year + ((startDate.month + 1) ~/ 12);
          startDate = NepaliDateTime(startDate.year, startDate.month);
          endDate = NepaliDateTime(year, month == 0 ? 12 : month);
          break;
        }

      case SelectOptionValues.choose: {
          NepaliDateTime? date = await showMaterialDatePicker(
            context: context,
            initialDate: NepaliDateTime.now(),
            firstDate: NepaliDateTime(1999),
            lastDate: NepaliDateTime(2199),
          );

          if (date == null) return;

          startDate = NepaliDateTime(date.year, date.month, date.day);
          endDate = startDate.add(Duration(days: 1));

          if (_startDate == startDate && _endDate == endDate) return;

          break;
        }

      case SelectOptionValues.all: {
        startDate = null;
        endDate = null;
      }
    }

    _startDate = startDate?.toDateTime();
    _endDate = endDate?.toDateTime();

    await _refresh();
    optionValue = value;
  }

  void _deleteItem(int id, int parentIndex) async {
    try {
      await isar.writeTxn(() async {
        await isar.items.delete(id);
        var pro = _products[parentIndex];
        pro.items.removeWhere((Item k) => k.id == id);
        if (pro.items.isEmpty) {
          await isar.soldItems.delete(pro.id);
          _products.remove(pro);
        }
      });

      setState(() {});

      Home.showAlert(true, context, 'sales_record_deleted'.tr());
    } catch (err) {
      Home.showAlert(false, context, 'sales_record_deleted_cant'.tr(namedArgs: {
        "message" : err.toString()
      }));
    }
  }

  Widget _buildListItem(soldItem item, int parentIndex) {
    var hasItem = expandedSold.contains(item.id);
    var itemList = item.items.toList();

    double totalProfit = 0 - item.discount;
    double totalSalesMoney = 0 - item.discount;

    for (var k in itemList) {
      MappedCategory? kCat = _categories[k.categoryId];

      if (kCat == null) continue;

      Product? pro = kCat.productMap[k.productId];

      if (pro == null) continue;

      dynamic m;

      if (pro.hasSubTypes) {
        m = pro.getSubItemData(k.subProductId!);
      } else {
        m = pro.getSelectedItem();
      }

      totalProfit += (m?.profit ?? 0) * k.quantity;
      totalSalesMoney += (m?.price ?? 0) * k.quantity;
    }

    const SizedBox spacer = SizedBox(width: 8);
    const SizedBox verticalSpacer = SizedBox(height: 12);
    const TextStyle moneyStyle = TextStyle(color : CustomColor.priceColor, fontWeight: FontWeight.w500);
    const TextStyle boldStyle = TextStyle(fontWeight: FontWeight.w500, color: Color.fromRGBO(33, 37, 41, 1));
    const Divider divider = Divider(color: CustomColor.borderColor);

    return Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            boxShadow:  [
              BoxShadow(
                  color: isSameDate(DateTime.now(), item.createdAt) ?
                    Colors.black45: CustomColor.borderColor,
                  spreadRadius: 0.3, blurRadius: 0.3)
            ],
            color: CustomColor.containerBackgroundColor
        ),
        child : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
                padding: const EdgeInsets.only(left: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.calendarClock, size: 21,),
                    spacer,
                    Text(toNepaliDateString(item.createdAt, context.locale), style: boldStyle.copyWith(
                      fontSize: 15
                    ),),

                    if (isSameDate(DateTime.now(), item.createdAt))
                      Text(' (${"today".tr()})', style: boldStyle.copyWith(
                        fontSize: 15,
                        color: CustomColor.textColor
                      ),)
                    else if (isSameDate(DateTime.now(), item.createdAt.add(Duration(days: 1))))
                      Text(' (${"yesterday".tr()})', style: boldStyle.copyWith(
                          fontSize: 15,
                          color: CustomColor.textColor
                      )),

                    const Spacer(),
                    IconButton(onPressed: (){
                      setState(() {
                        if (hasItem) {
                          expandedSold.remove(item.id);
                        }
                        else {
                          expandedSold.add(item.id);
                        }
                      });
                    }, icon: hasItem ? Icon(LucideIcons.chevronUp) : Icon(LucideIcons.chevronDown)),
                  ],
                )),
            if (hasItem) ...[divider, Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 15
                ),
                child : Column(children: [
                  Row(
                    children: [
                      Icon(Icons.monetization_on_outlined),
                      spacer,
                      Text('${"total_sales_amount".tr()} : ', style: boldStyle,),
                      const Spacer(),
                      Text(tr(
                          "currency",
                          namedArgs: {
                            "price" : totalSalesMoney.toString()
                          }
                      ), style: moneyStyle,)
                    ],
                  ),
                  verticalSpacer,
                  Row(
                    children: [
                      Icon(LucideIcons.trendingUp),
                      spacer,
                      Text('${"total_profit".tr()} : ', style: boldStyle,),
                      const Spacer(),
                      Text(tr(
                          "currency",
                          namedArgs: {
                            "price" : totalProfit.toString()
                          }
                      ), style: moneyStyle)
                    ],
                  ),
                  verticalSpacer,
                  Row(
                    children: [
                      Icon(LucideIcons.tags),
                      spacer,
                      Text('${"discount".tr()} : ',style: boldStyle,),
                      const Spacer(),
                      Text(tr(
                          "currency",
                          namedArgs: {
                            "price" : item.discount.toString()
                          }
                      ), style: moneyStyle.copyWith(color: CustomColor.failureColor))
                    ],
                  ),
                ])),
              divider,
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child : Column(
                      children: [
                        Row(
                            children: [
                              Icon(LucideIcons.clipboardList, color: CustomColor.headingColor,),
                              spacer,
                              Text('${"sold_products".tr()} :', style: boldStyle.copyWith(
                                  color: CustomColor.headingColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600
                              ),),
                            ]),
                        verticalSpacer,
                        ListView.separated(
                          separatorBuilder: (context, index) => const SizedBox(height: 10),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: item.items.length,
                          itemBuilder: (context, index) {
                            return _buildListItemExpanded(itemList[index], index, parentIndex);
                          },
                        )]))]
            else SizedBox()
          ],
        )
    );
  }

  Widget _buildListItemExpanded(Item item, int selfIndex, int parentIndex) {
    MappedCategory? cat = _categories[item.categoryId];
    Product? pro = cat?.productMap[item.productId];
    String? formattedQuantity;
    var selectedItem;

    String? formattedPrice;

    if (cat != null && pro != null) {
      selectedItem = item.subProductId != null ?
          pro.getSubItemData(item.subProductId!) :
          pro.getSelectedItem();

      formattedQuantity = item.quantity.toInt() != item.quantity
          ? item.quantity.toString()
          : item.quantity.toStringAsFixed(0);

      formattedPrice = tr('currency', namedArgs: {
        "price": (selectedItem?.price ?? 0).toString()
      });

    }

    TextStyle style = const TextStyle(fontWeight: FontWeight.w500);

    return Container(
      key: ValueKey(item.id),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Color.fromRGBO(222, 226, 230, 1)),
        borderRadius:  BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.all(7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: selectedItem != null ? [
          ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child : ImageBase(
                  key: ValueKey(item.id),
                  selectedItem
              )
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(pro!.name.dtr(), style: style),
                    const SizedBox(width: 8),
                    if (pro.hasSubTypes)
                      Container(
                        decoration : BoxDecoration(
                            color: CustomColor.headingColor,
                          borderRadius: BorderRadius.circular(4)
                        ),
                        padding : EdgeInsets.symmetric(
                          vertical: 2.5,
                          horizontal: 6
                        ),
                          child : Text(
                        (selectedItem as ProductSubType).displayName.dtr().toUpperCase(),
                        style: style.copyWith(
                           fontSize : 11.4,
                            color: CustomColor.activeTextColor,
                        ),
                      )),
                    const Spacer(),
                    SizedBox(
                        width: 25,
                        height: 25,
                        child:
                    PopupMenuButton<ProductActionList>(
                      iconSize: 20,
                      splashRadius: 9,
                      color: Colors.white,
                      padding: EdgeInsets.zero,
                      onSelected: (ProductActionList value) {
                        switch (value) {
                          case ProductActionList.delete :
                            _deleteItem(item.id, parentIndex);
                            break;
                        }
                      },
                      itemBuilder: (_) => ProductActionList.values.map(
                          (ProductActionList value) {
                            return PopupMenuItem(
                              value: value,
                              child : Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children : [
                                  HeroIcon(
                                      value.icon,
                                    size: 20,
                                    color: CustomColor.textColor
                                  ),
                                  const SizedBox(width: 5,),
                                  Text(value.label.tr(), style: TextStyle(
                                      color: CustomColor.textColor
                                  ))
                                ]
                              )
                            );
                          }
                      ).toList(),
                    ))
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      formattedPrice!,
                      style: style.copyWith(color: CustomColor.priceColor),
                    ),
                    const SizedBox(width: 3),
                    Text('\u00D7', style: style.copyWith(
                      fontSize: 18
                    )),
                    const SizedBox(width: 3),
                    Text(
                      formattedQuantity!,
                      style: style.copyWith(color: Colors.redAccent),
                    ),
                    const Spacer(),
                    Padding(
                        padding: EdgeInsets.only(
                            right: 6
                        ),
                        child : Text(
                          tr(
                            'currency',
                            namedArgs: {
                              'price':
                              (item.quantity * selectedItem.price).toString()
                            },
                          ),
                          style: style.copyWith(
                              color : CustomColor.priceColor
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),
        ] : [
          const Spacer(),
          Text("unknown_item".tr()),
          const Spacer(),
          IconButton(
              onPressed: () =>  _deleteItem(item.id, parentIndex),
              icon: HeroIcon(ProductActionList.delete.icon, size: 20, color: CustomColor.textColor)
          )
        ],
      ),
    );
  }
}
