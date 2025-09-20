import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:isar/isar.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:sales_tracker/db/models/schemas.dart' as Schemas;
import 'package:sales_tracker/providers/providers.dart';
import 'package:sales_tracker/screens/imageBase.dart';
import 'package:sales_tracker/screens/utility/Colors.dart';
import 'package:sales_tracker/screens/utility/Classes.dart';

dynamic checkIntableOfFloat(double k) {
  int j = k.toInt();
  if (j == k) return j;
  return k;
}

Widget loadingWidget() {
  return Center(
      child : LoadingAnimationWidget.threeArchedCircle(
          color: CustomColor.headingColor,
          size: 50
      ));
}

void showAlert(bool success, BuildContext context, String message) {
  late Flushbar flush;
  Color color = success ?
  Color.fromRGBO(60, 159, 127, 1): CustomColor.failureColor;

  flush = Flushbar(
    messageText: Text(message,
      style: TextStyle(fontWeight: FontWeight.w500, color : color),),
    shouldIconPulse: false,
    duration: const Duration(seconds: 2),
    flushbarPosition: FlushbarPosition.TOP,
    margin: const EdgeInsets.all(12),
    borderRadius: BorderRadius.circular(8),
    backgroundColor: Color.fromRGBO(230, 244, 241, 1),
    icon: Icon(success ? Icons.check_circle : Icons.warning, color : color),
    mainButton: TextButton(
      onPressed: () {
        flush.dismiss();
      },
      child: const Icon(Icons.close, color: CustomColor.primaryColor),
    ),
  )..show(context);
}

class NoStretchScrollBehavior extends MaterialScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
      BuildContext context,
      Widget child,
      ScrollableDetails details,
      ) {

    return GlowingOverscrollIndicator(
      axisDirection: details.direction,
      color: CustomColor.headingColor,
      child: child,
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  Set<String> selectedCartItems = {};
  Map<int, bool> _expandedCategory = {};
  List<Schemas.Category> cats = [];
  Map<int, List<Schemas.Product>> _cachedCatProducts = {};
  Map<String, CartItem> _products = {};
  bool isLoading = false;
  bool _showingSavedWidget = false;
  double _discount = 0;
  double _itemsPrice = 0;
  late Isar isar;

  // For keyboard Only
  final TextEditingController _controller = TextEditingController();
  final _focusNode = FocusNode();

  void _startEditing() {
    FocusScope.of(context).unfocus();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      FocusScope.of(context).requestFocus(_focusNode);
    });
  }

  void _handleSubmit(String value) {
    _focusNode.unfocus();
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _refreshData() async {
    if (isLoading) return;

    setDefault();
    _expandedCategory = {};
    _products = {};

    // await Provider.of<CategoryProvider>(context, listen: false).fetchCategories();
    setState(() {});
  }

  void setDefault() {
    _discount = 0;
    _controller.value = TextEditingValue(text: '0');
    selectedCartItems.clear();
      _itemsPrice = 0;
      _showingSavedWidget = false;
  }

  @override
  void initState() {
    super.initState();
    isar = Provider.of<Isar>(context, listen: false);
    cats = Provider.of<List<Schemas.Category>>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return RefreshIndicator(
                  color: CustomColor.headingColor,
                  backgroundColor: CustomColor.scaffoldBackgroundColor,
                  onRefresh: _refreshData,
                  child: Column(
                      children: [
                        Expanded(
                            child : Stack(
                                children: [
                                  _categoriesListView(cats),
                                  Stack(
                                      children : [
                                        Visibility(
                                            visible : _showingSavedWidget,
                                            child: GestureDetector(
                                              onTap: _closeShowingSavedWidget,
                                              child: Container(color: Colors.black54),
                                            )),
                                        Positioned.fill(
                                          key : ValueKey<String>("all_data"),
                                            child : Align(
                                                alignment : Alignment.bottomCenter,
                                                child : _showSavedProductsItems()
                                            )
                                        ),
                                      ]
                                  )
                                ]
                            )),
                        _totalAmountBuilder(),
                      ]
                  ),
                );
  }

  Widget _categoriesListView(List<Schemas.Category> categories) {
    const divider = Divider(color: CustomColor.borderColor);


    return ScrollConfiguration(
      behavior: NoStretchScrollBehavior(),
        child : ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];

        if (_cachedCatProducts[category.id] == null) {
            _cachedCatProducts[category.id] = category.products.toList();

            _cachedCatProducts[category.id]?.sort((Schemas.Product a, Schemas.Product b) {
              return (a.price ?? 0).compareTo(b.price ?? 0);
            });
        }

        final catProducts = _cachedCatProducts[category.id] ?? [];

        return Container(
          padding: EdgeInsets.symmetric(
            vertical: 6
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: CustomColor.containerBackgroundColor,
              boxShadow: [
                BoxShadow(color: CustomColor.borderColor, spreadRadius: 0.3, blurRadius: 0.3)
              ]
          ),
          key: ValueKey<int>(category.id),
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  right: 2,
                  left: 16
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 1.2,),
                        Icon(LucideIcons.ferrisWheel, color: CustomColor.topicColor),
                        const SizedBox(width: 7),
                        Text(
                          category.name.dtr(),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: CustomColor.topicColor,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Icon(
                        _expandedCategory[category.id] ?? true ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                        color: CustomColor.topicColor,
                      ),

                      onPressed: () {
                        setState(() {
                          _expandedCategory[category.id] = !(_expandedCategory[category.id] ?? true);
                        });
                      },
                    ),
                  ],
                ),
              ),

              if (_expandedCategory[category.id] ?? true)
                Column(
                  key : ValueKey<int>(category.id),
                    children: [
                      divider,
                      ListView.separated(
                        key : PageStorageKey('products_list_${category.id}'),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: catProducts.length,
                        itemBuilder: (context, index) {
                          return _buildListItem(catProducts[index], category.id, category.mode);
                        },
                        separatorBuilder: (_, __) => divider,
                      ),
                    ],
                  ),
            ]
          ),
        );
      },
    ));
  }

  void _closeShowingSavedWidget() {
    setState(() {
      _showingSavedWidget = false;
    });
  }

  void _saveSelectedItems() async {
    setState(() {
      isLoading = true;
    });

    try {
      final date = DateTime.now();
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(Duration(days: 1));

      await isar.writeTxn(() async {
        var existing = await isar.soldItems.filter()
            .createdAtBetween(
                startOfDay, endOfDay, includeLower: true, includeUpper: false
        ).findFirst();

        if (existing == null) {
          existing = Schemas.soldItem(
            createdAt: date,
            discount: _discount,
          );
        } else if (_discount > 0) {
          existing.discount += _discount;
        }

        await isar.soldItems.put(existing);

        for (var productCode in selectedCartItems) {
          var product = _products[productCode]!;
          Schemas.Item kItem = Schemas.Item(
            quantity: product.quantity,
            categoryId: product.categoryId,
            productId: product.product.id,
            subProductId: product.product.hasSubTypes ?
            product.product.selectedSubItemId : null,
          );

          Schemas.Item? existingItem = await existing.items.filter().categoryIdEqualTo(
            kItem.categoryId
          ).productIdEqualTo(
            kItem.productId
          ).subProductIdEqualTo(
            kItem.subProductId
          ).findFirst();

          if (existingItem != null) {
            existingItem.quantity = kItem.quantity + existingItem.quantity;
            await isar.items.put(
                existingItem
            );
            continue;
          }

          await isar.items.put(
            kItem
          );

          existing.items.add(kItem);
        }

        await existing.items.save();
      });

      setDefault();
      _products.forEach((String key, CartItem item) => item.refresh());
      showAlert(true, context, 'isar.saved'.tr());
    } catch (err) {
      showAlert(false, context, 'isar.failed'.tr(namedArgs: {
        "message" : err.toString()
      }));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Widget _showSavedProductsItems() {
    var mediaHeight = MediaQuery.of(context).size.height;

    return AnimatedContainer(
      curve: Curves.easeInOutSine,
      padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color:  Colors.white,
          boxShadow: [BoxShadow(
            color : Colors.black.withAlpha(30),
            offset: Offset(0, -1)
          )],
          borderRadius: const BorderRadius.only(
            topLeft : Radius.circular(10),
            topRight: Radius.circular(10)
          )
        ),
        height: _showingSavedWidget ? mediaHeight * 0.5 : 0,
          duration: Duration(milliseconds: 500),
          child: _showingSavedWidget ? SingleChildScrollView(
            child: Column(
              spacing: 5,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
    children: [
              Row(
                mainAxisSize: MainAxisSize.max,
                children : [
                  const Spacer(),
                Icon(Icons.receipt_long, color: CustomColor.primaryColor,),
                SizedBox(width: 5),
                Text(tr("bill_summary"), style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color : CustomColor.primaryColor
                ),),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(onPressed: _closeShowingSavedWidget, icon: Icon(Icons.close), color: CustomColor.secondaryColor,),
                  ),
                  const SizedBox(width: 9)
              ]
              ),
               _showSelectedItemsListView()
            ],
          )) : SizedBox(),
        );
  }

  Widget _showSelectedItemListViewItem({ required Icon icon, required String text, required String amount, bool isPositive = true}) {
    var formattedAmount = tr('currency', namedArgs: {
      "price" : amount
    });

    const TextStyle textStyle = TextStyle(fontWeight: FontWeight.w500);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        padding: EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 19,
        ),
    decoration: BoxDecoration(
      boxShadow: const [
        BoxShadow(color: CustomColor.borderColor, spreadRadius: 0.3, blurRadius: 0.3)
      ],
      borderRadius: BorderRadius.circular(15),
      color : CustomColor.containerBackgroundColor,
    ),
    child : Row(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
    children : [
    icon,
    const SizedBox(width: 7),
    Text(text, style: textStyle),
    const Spacer(),
    Text(isPositive ? formattedAmount : '-$formattedAmount', style: TextStyle(
      color: isPositive ? CustomColor.priceColor : CustomColor.discountColor,
    ).merge(textStyle))
    ]));
  }

  Widget _showSelectedItemsListView() {
    return Column(
        children : [
          _showSelectedItemListViewItem(
            icon : Icon(Icons.monetization_on_outlined),
            text : tr('total_purchase'),
            amount : _itemsPrice.toString(),
          ),
          GestureDetector(
            child: _showSelectedItemListViewItem(
              icon : Icon(LucideIcons.tags),
              text : tr('discount'),
              amount : _discount.toString(),
              isPositive: false,
          ),
            onTap: () => _startEditing(),
          ),
          Offstage(
            child: TextField(
              focusNode: _focusNode,
              controller: _controller,
              onSubmitted: _handleSubmit,
              onChanged: (String value) {
                setState(() {
                  double amount = double.tryParse(value) ?? 0;
                  setState(() {
                    _discount = amount;
                  });
                });
              },
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*'))],
            ),
          ),
          const Divider(color: CustomColor.borderColor,),
          _showSelectedItemListViewItem(
            icon : Icon(LucideIcons.calculator),
            text : tr('total'),
            amount : (_itemsPrice - _discount).toString(),
          )
        ]
    );
  }

  Widget _totalAmountBuilder() {
    _itemsPrice = 0;

      for (var selectedId in selectedCartItems) {
        CartItem? product = _products[selectedId];

        if (product == null) continue;

        _itemsPrice += (product.product
            .getSelectedItem()?.price).toDouble() * product.quantity;
      }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: CustomColor.activeBackgroundColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(color: CustomColor.borderColor, spreadRadius: 0.3, blurRadius: 0.3)
        ]
      ),
      padding: const EdgeInsets.symmetric(
        vertical: 5,
        horizontal: 17
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
              onTap: () {
                setState(() {
                  _showingSavedWidget = !_showingSavedWidget;
                });
              }, child : Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children : [
              Icon(
                  LucideIcons.calculator,
                  color : CustomColor.primaryColor
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children : [
                  Row(
                    children: [
              Text(
                  '${tr('total')} : ',
                  style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13.7,
                      color : CustomColor.primaryColor
                  )
              ),
              Text(
                tr('currency', namedArgs: {
                  'price' : (_itemsPrice - _discount).toString()
                }),
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                    color : CustomColor.priceColor,
                  fontSize: 15
                )
              )]),
                  _discount > 0 ? Row(
                    children: [
                      Text('${tr('discount')} : ', style: TextStyle(
                        fontSize: 11.2,
                        fontWeight: FontWeight.w500,
                        color: CustomColor.secondaryColor
                      )),
                          Text(tr('currency', namedArgs: {
                            'price' : _discount.toString()
                          }), style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color : CustomColor.discountColor
                          ),)
                    ],
                  ): SizedBox()
                ])
            ])
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4)
              ),
              maximumSize: Size(double.infinity, 33),
              minimumSize: Size(15, 33),
              padding: EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 15
              ),
              backgroundColor: CustomColor.activeButtonBackground,
              foregroundColor: CustomColor.activeTextColor
            ),
            onPressed: (!isLoading && _itemsPrice > 0) ? _saveSelectedItems : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children : isLoading ? [
                LoadingAnimationWidget.progressiveDots(
                  color: CustomColor.activeTextColor,
                  size: 19
                )
              ] : [
                Icon(Icons.save, size: 17),
                SizedBox(width: 5),
                Text(
                  tr('save', namedArgs: {
                    "quantity" : selectedCartItems.length.toString()
                  }),
                  style: TextStyle(
                    fontSize: 13
                  ),
                )
              ]
          )),
        ],
      ),
    );
  }

  void switchSelection(String id) {
    if (isLoading) return;

    setState(() {
      CartItem product = _products[id]!;

      if (product.isSelected) {
        selectedCartItems.remove(product.id);
      } else {
        selectedCartItems.add(product.id);
      }

      _products[id]!.isSelected = !_products[id]!.isSelected;
    });
  }

  void incrementFromId(String id, double mode) {
    setState(() {
      CartItem product = _products[id]!;
      product.quantity += mode;
    });
  }

  Function()? decrementFromId(String id, double mode) {
    CartItem product = _products[id]!;

    if (product.quantity <= mode) return null;
    return () {
      setState(() {
        product.quantity -= mode;
      });
    };
  }

  Widget _buildSubProducts(Schemas.Product product, String uid, double mode) {
    final List<Schemas.ProductSubType> subItems = product.subTypes.toList();

    return SizedBox(
        height: 23.4,
        child : Row(
      children: subItems.map((subItem) {
        var isSelected = product.selectedSubItemId == subItem.id;
        return Padding(
          padding: const EdgeInsets.only(right: 10, left: 2.1),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isSelected ? CustomColor.activeSubItemBackgroundColor : CustomColor.activeTextColor,
              minimumSize: Size(47, 22),
              padding: const EdgeInsets.symmetric(horizontal: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            onPressed: () {
              if (isSelected || isLoading) return;

              setState(() {
                product.selectedSubItemId = subItem.id;
             });
            },
            child: Text(
              subItem.displayName.dtr().toUpperCase(),
              style: TextStyle(
                fontSize: 10.4,
                color: isSelected ? CustomColor.activeTextColor : CustomColor.activeSubItemBackgroundColor,
              ),
            ),
          ),
        );
      }).toList(),
    ));
  }


  Widget _quantitySelector({ required Schemas.Product product, parentId, id, required double mode }) {
    _products[id] ??= CartItem(product: product, categoryId: parentId, id : id);

    final style = ElevatedButton.styleFrom(
      padding: EdgeInsets.zero,
      minimumSize: const Size(20, 20),
      backgroundColor: CustomColor.quantitySelectorBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return SizedBox(
      height: 20,
      child: Row(
        children: [
          ElevatedButton(
            style: style,
            onPressed: isLoading ? null : decrementFromId(id, mode),
            child: Icon(Icons.remove, size: 12, color: CustomColor.secondaryColor),
          ),
          SizedBox(
            width: 30,
            child: AnimatedSwitcher(
                duration: Duration(milliseconds: 350),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
              child : Text(
              mode.toInt() != mode ? _products[id]!.quantity.toString() : _products[id]!.quantity.toStringAsFixed(0),
                key: ValueKey<double>(_products[id]!.quantity),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color : CustomColor.primaryColor),
            )),
          ),
          ElevatedButton(
            style: style,
            onPressed: isLoading ? null : () => incrementFromId(id, mode),
            child: Icon(Icons.add, size: 12, color: CustomColor.secondaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(Schemas.Product product, parentId, mode) {
        final String uid = parentId.toString() + product.id.toString();
        final selectedProduct = product.getSelectedItem();

        return Container(
          key: ValueKey<String>(uid),
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 5),
          child: Row(
            children: [
              Transform.scale(
            scale: 1.15,
                  child:
              Checkbox(
                side: BorderSide(width: 0.9, color: CustomColor.textColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(3.2),
                ),
                fillColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.blue;
                  }
                  return Colors.white;
                }),
                checkColor: Colors.white,
                value: _products[uid]?.isSelected ?? false,
                onChanged: (_) => switchSelection(uid),
              )),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child : AnimatedSwitcher(
                    transitionBuilder: (child, Animation<double> animation) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    duration: Duration(milliseconds: 300),
                    child :
                    ImageBase(
                    selectedProduct,
                    key: ValueKey<String>("${uid}_${selectedProduct.id}")))
              ),
              const SizedBox(width: 11.2),
              Expanded(
                child: Column(
                  spacing: 6.3,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name.dtr(),
                      style: TextStyle(
                        fontSize: 14.6,
                        fontWeight: FontWeight.w600,
                        color: CustomColor.primaryColor,
                        letterSpacing: 0.4,
                      ),
                    ),
                    if (product.hasSubTypes) SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child : _buildSubProducts(product, uid, mode),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "currency".tr(namedArgs: {
                            "price" : checkIntableOfFloat(selectedProduct?.price ?? 0).toString()
                          }),
                          style: TextStyle(
                            fontSize: 14.6,
                            fontWeight: FontWeight.w500,
                            color: CustomColor.priceColor,
                            letterSpacing: 0.2,
                          ),
                        ),
                        _quantitySelector(product : product, id : uid, parentId : parentId, mode: mode),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
  }
}
