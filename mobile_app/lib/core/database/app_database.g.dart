// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _productTmplIdMeta =
      const VerificationMeta('productTmplId');
  @override
  late final GeneratedColumn<int> productTmplId = GeneratedColumn<int>(
      'product_tmpl_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _defaultCodeMeta =
      const VerificationMeta('defaultCode');
  @override
  late final GeneratedColumn<String> defaultCode = GeneratedColumn<String>(
      'default_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _listPriceMeta =
      const VerificationMeta('listPrice');
  @override
  late final GeneratedColumn<double> listPrice = GeneratedColumn<double>(
      'list_price', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _qtyAvailableMeta =
      const VerificationMeta('qtyAvailable');
  @override
  late final GeneratedColumn<double> qtyAvailable = GeneratedColumn<double>(
      'qty_available', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _uomNameMeta =
      const VerificationMeta('uomName');
  @override
  late final GeneratedColumn<String> uomName = GeneratedColumn<String>(
      'uom_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Und'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _categoryNameMeta =
      const VerificationMeta('categoryName');
  @override
  late final GeneratedColumn<String> categoryName = GeneratedColumn<String>(
      'category_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('General'));
  static const VerificationMeta _taxesJsonMeta =
      const VerificationMeta('taxesJson');
  @override
  late final GeneratedColumn<String> taxesJson = GeneratedColumn<String>(
      'taxes_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  static const VerificationMeta _hasImageMeta =
      const VerificationMeta('hasImage');
  @override
  late final GeneratedColumn<bool> hasImage = GeneratedColumn<bool>(
      'has_image', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("has_image" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _imageUrlMeta =
      const VerificationMeta('imageUrl');
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
      'image_url', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
      'active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _writeDateMeta =
      const VerificationMeta('writeDate');
  @override
  late final GeneratedColumn<String> writeDate = GeneratedColumn<String>(
      'write_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        productTmplId,
        name,
        defaultCode,
        barcode,
        listPrice,
        qtyAvailable,
        uomName,
        categoryId,
        categoryName,
        taxesJson,
        hasImage,
        imageUrl,
        active,
        writeDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(Insertable<Product> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_tmpl_id')) {
      context.handle(
          _productTmplIdMeta,
          productTmplId.isAcceptableOrUnknown(
              data['product_tmpl_id']!, _productTmplIdMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('default_code')) {
      context.handle(
          _defaultCodeMeta,
          defaultCode.isAcceptableOrUnknown(
              data['default_code']!, _defaultCodeMeta));
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('list_price')) {
      context.handle(_listPriceMeta,
          listPrice.isAcceptableOrUnknown(data['list_price']!, _listPriceMeta));
    }
    if (data.containsKey('qty_available')) {
      context.handle(
          _qtyAvailableMeta,
          qtyAvailable.isAcceptableOrUnknown(
              data['qty_available']!, _qtyAvailableMeta));
    }
    if (data.containsKey('uom_name')) {
      context.handle(_uomNameMeta,
          uomName.isAcceptableOrUnknown(data['uom_name']!, _uomNameMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    }
    if (data.containsKey('category_name')) {
      context.handle(
          _categoryNameMeta,
          categoryName.isAcceptableOrUnknown(
              data['category_name']!, _categoryNameMeta));
    }
    if (data.containsKey('taxes_json')) {
      context.handle(_taxesJsonMeta,
          taxesJson.isAcceptableOrUnknown(data['taxes_json']!, _taxesJsonMeta));
    }
    if (data.containsKey('has_image')) {
      context.handle(_hasImageMeta,
          hasImage.isAcceptableOrUnknown(data['has_image']!, _hasImageMeta));
    }
    if (data.containsKey('image_url')) {
      context.handle(_imageUrlMeta,
          imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta));
    }
    if (data.containsKey('active')) {
      context.handle(_activeMeta,
          active.isAcceptableOrUnknown(data['active']!, _activeMeta));
    }
    if (data.containsKey('write_date')) {
      context.handle(_writeDateMeta,
          writeDate.isAcceptableOrUnknown(data['write_date']!, _writeDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      productTmplId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_tmpl_id']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      defaultCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_code'])!,
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode'])!,
      listPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}list_price'])!,
      qtyAvailable: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}qty_available'])!,
      uomName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}uom_name'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id']),
      categoryName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category_name'])!,
      taxesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taxes_json'])!,
      hasImage: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_image'])!,
      imageUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}image_url']),
      active: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}active'])!,
      writeDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}write_date']),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final int id;
  final int? productTmplId;
  final String name;
  final String defaultCode;
  final String barcode;
  final double listPrice;
  final double qtyAvailable;
  final String uomName;
  final int? categoryId;
  final String categoryName;
  final String taxesJson;
  final bool hasImage;
  final String? imageUrl;
  final bool active;
  final String? writeDate;
  const Product(
      {required this.id,
      this.productTmplId,
      required this.name,
      required this.defaultCode,
      required this.barcode,
      required this.listPrice,
      required this.qtyAvailable,
      required this.uomName,
      this.categoryId,
      required this.categoryName,
      required this.taxesJson,
      required this.hasImage,
      this.imageUrl,
      required this.active,
      this.writeDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || productTmplId != null) {
      map['product_tmpl_id'] = Variable<int>(productTmplId);
    }
    map['name'] = Variable<String>(name);
    map['default_code'] = Variable<String>(defaultCode);
    map['barcode'] = Variable<String>(barcode);
    map['list_price'] = Variable<double>(listPrice);
    map['qty_available'] = Variable<double>(qtyAvailable);
    map['uom_name'] = Variable<String>(uomName);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['category_name'] = Variable<String>(categoryName);
    map['taxes_json'] = Variable<String>(taxesJson);
    map['has_image'] = Variable<bool>(hasImage);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || writeDate != null) {
      map['write_date'] = Variable<String>(writeDate);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      productTmplId: productTmplId == null && nullToAbsent
          ? const Value.absent()
          : Value(productTmplId),
      name: Value(name),
      defaultCode: Value(defaultCode),
      barcode: Value(barcode),
      listPrice: Value(listPrice),
      qtyAvailable: Value(qtyAvailable),
      uomName: Value(uomName),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      categoryName: Value(categoryName),
      taxesJson: Value(taxesJson),
      hasImage: Value(hasImage),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      active: Value(active),
      writeDate: writeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(writeDate),
    );
  }

  factory Product.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<int>(json['id']),
      productTmplId: serializer.fromJson<int?>(json['productTmplId']),
      name: serializer.fromJson<String>(json['name']),
      defaultCode: serializer.fromJson<String>(json['defaultCode']),
      barcode: serializer.fromJson<String>(json['barcode']),
      listPrice: serializer.fromJson<double>(json['listPrice']),
      qtyAvailable: serializer.fromJson<double>(json['qtyAvailable']),
      uomName: serializer.fromJson<String>(json['uomName']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      categoryName: serializer.fromJson<String>(json['categoryName']),
      taxesJson: serializer.fromJson<String>(json['taxesJson']),
      hasImage: serializer.fromJson<bool>(json['hasImage']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      active: serializer.fromJson<bool>(json['active']),
      writeDate: serializer.fromJson<String?>(json['writeDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productTmplId': serializer.toJson<int?>(productTmplId),
      'name': serializer.toJson<String>(name),
      'defaultCode': serializer.toJson<String>(defaultCode),
      'barcode': serializer.toJson<String>(barcode),
      'listPrice': serializer.toJson<double>(listPrice),
      'qtyAvailable': serializer.toJson<double>(qtyAvailable),
      'uomName': serializer.toJson<String>(uomName),
      'categoryId': serializer.toJson<int?>(categoryId),
      'categoryName': serializer.toJson<String>(categoryName),
      'taxesJson': serializer.toJson<String>(taxesJson),
      'hasImage': serializer.toJson<bool>(hasImage),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'active': serializer.toJson<bool>(active),
      'writeDate': serializer.toJson<String?>(writeDate),
    };
  }

  Product copyWith(
          {int? id,
          Value<int?> productTmplId = const Value.absent(),
          String? name,
          String? defaultCode,
          String? barcode,
          double? listPrice,
          double? qtyAvailable,
          String? uomName,
          Value<int?> categoryId = const Value.absent(),
          String? categoryName,
          String? taxesJson,
          bool? hasImage,
          Value<String?> imageUrl = const Value.absent(),
          bool? active,
          Value<String?> writeDate = const Value.absent()}) =>
      Product(
        id: id ?? this.id,
        productTmplId:
            productTmplId.present ? productTmplId.value : this.productTmplId,
        name: name ?? this.name,
        defaultCode: defaultCode ?? this.defaultCode,
        barcode: barcode ?? this.barcode,
        listPrice: listPrice ?? this.listPrice,
        qtyAvailable: qtyAvailable ?? this.qtyAvailable,
        uomName: uomName ?? this.uomName,
        categoryId: categoryId.present ? categoryId.value : this.categoryId,
        categoryName: categoryName ?? this.categoryName,
        taxesJson: taxesJson ?? this.taxesJson,
        hasImage: hasImage ?? this.hasImage,
        imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
        active: active ?? this.active,
        writeDate: writeDate.present ? writeDate.value : this.writeDate,
      );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      productTmplId: data.productTmplId.present
          ? data.productTmplId.value
          : this.productTmplId,
      name: data.name.present ? data.name.value : this.name,
      defaultCode:
          data.defaultCode.present ? data.defaultCode.value : this.defaultCode,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      listPrice: data.listPrice.present ? data.listPrice.value : this.listPrice,
      qtyAvailable: data.qtyAvailable.present
          ? data.qtyAvailable.value
          : this.qtyAvailable,
      uomName: data.uomName.present ? data.uomName.value : this.uomName,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      categoryName: data.categoryName.present
          ? data.categoryName.value
          : this.categoryName,
      taxesJson: data.taxesJson.present ? data.taxesJson.value : this.taxesJson,
      hasImage: data.hasImage.present ? data.hasImage.value : this.hasImage,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      active: data.active.present ? data.active.value : this.active,
      writeDate: data.writeDate.present ? data.writeDate.value : this.writeDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('productTmplId: $productTmplId, ')
          ..write('name: $name, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('listPrice: $listPrice, ')
          ..write('qtyAvailable: $qtyAvailable, ')
          ..write('uomName: $uomName, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('taxesJson: $taxesJson, ')
          ..write('hasImage: $hasImage, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('active: $active, ')
          ..write('writeDate: $writeDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      productTmplId,
      name,
      defaultCode,
      barcode,
      listPrice,
      qtyAvailable,
      uomName,
      categoryId,
      categoryName,
      taxesJson,
      hasImage,
      imageUrl,
      active,
      writeDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.productTmplId == this.productTmplId &&
          other.name == this.name &&
          other.defaultCode == this.defaultCode &&
          other.barcode == this.barcode &&
          other.listPrice == this.listPrice &&
          other.qtyAvailable == this.qtyAvailable &&
          other.uomName == this.uomName &&
          other.categoryId == this.categoryId &&
          other.categoryName == this.categoryName &&
          other.taxesJson == this.taxesJson &&
          other.hasImage == this.hasImage &&
          other.imageUrl == this.imageUrl &&
          other.active == this.active &&
          other.writeDate == this.writeDate);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<int> id;
  final Value<int?> productTmplId;
  final Value<String> name;
  final Value<String> defaultCode;
  final Value<String> barcode;
  final Value<double> listPrice;
  final Value<double> qtyAvailable;
  final Value<String> uomName;
  final Value<int?> categoryId;
  final Value<String> categoryName;
  final Value<String> taxesJson;
  final Value<bool> hasImage;
  final Value<String?> imageUrl;
  final Value<bool> active;
  final Value<String?> writeDate;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.productTmplId = const Value.absent(),
    this.name = const Value.absent(),
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.listPrice = const Value.absent(),
    this.qtyAvailable = const Value.absent(),
    this.uomName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.taxesJson = const Value.absent(),
    this.hasImage = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.active = const Value.absent(),
    this.writeDate = const Value.absent(),
  });
  ProductsCompanion.insert({
    this.id = const Value.absent(),
    this.productTmplId = const Value.absent(),
    required String name,
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.listPrice = const Value.absent(),
    this.qtyAvailable = const Value.absent(),
    this.uomName = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.categoryName = const Value.absent(),
    this.taxesJson = const Value.absent(),
    this.hasImage = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.active = const Value.absent(),
    this.writeDate = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Product> custom({
    Expression<int>? id,
    Expression<int>? productTmplId,
    Expression<String>? name,
    Expression<String>? defaultCode,
    Expression<String>? barcode,
    Expression<double>? listPrice,
    Expression<double>? qtyAvailable,
    Expression<String>? uomName,
    Expression<int>? categoryId,
    Expression<String>? categoryName,
    Expression<String>? taxesJson,
    Expression<bool>? hasImage,
    Expression<String>? imageUrl,
    Expression<bool>? active,
    Expression<String>? writeDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productTmplId != null) 'product_tmpl_id': productTmplId,
      if (name != null) 'name': name,
      if (defaultCode != null) 'default_code': defaultCode,
      if (barcode != null) 'barcode': barcode,
      if (listPrice != null) 'list_price': listPrice,
      if (qtyAvailable != null) 'qty_available': qtyAvailable,
      if (uomName != null) 'uom_name': uomName,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      if (taxesJson != null) 'taxes_json': taxesJson,
      if (hasImage != null) 'has_image': hasImage,
      if (imageUrl != null) 'image_url': imageUrl,
      if (active != null) 'active': active,
      if (writeDate != null) 'write_date': writeDate,
    });
  }

  ProductsCompanion copyWith(
      {Value<int>? id,
      Value<int?>? productTmplId,
      Value<String>? name,
      Value<String>? defaultCode,
      Value<String>? barcode,
      Value<double>? listPrice,
      Value<double>? qtyAvailable,
      Value<String>? uomName,
      Value<int?>? categoryId,
      Value<String>? categoryName,
      Value<String>? taxesJson,
      Value<bool>? hasImage,
      Value<String?>? imageUrl,
      Value<bool>? active,
      Value<String?>? writeDate}) {
    return ProductsCompanion(
      id: id ?? this.id,
      productTmplId: productTmplId ?? this.productTmplId,
      name: name ?? this.name,
      defaultCode: defaultCode ?? this.defaultCode,
      barcode: barcode ?? this.barcode,
      listPrice: listPrice ?? this.listPrice,
      qtyAvailable: qtyAvailable ?? this.qtyAvailable,
      uomName: uomName ?? this.uomName,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      taxesJson: taxesJson ?? this.taxesJson,
      hasImage: hasImage ?? this.hasImage,
      imageUrl: imageUrl ?? this.imageUrl,
      active: active ?? this.active,
      writeDate: writeDate ?? this.writeDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productTmplId.present) {
      map['product_tmpl_id'] = Variable<int>(productTmplId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (defaultCode.present) {
      map['default_code'] = Variable<String>(defaultCode.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (listPrice.present) {
      map['list_price'] = Variable<double>(listPrice.value);
    }
    if (qtyAvailable.present) {
      map['qty_available'] = Variable<double>(qtyAvailable.value);
    }
    if (uomName.present) {
      map['uom_name'] = Variable<String>(uomName.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (categoryName.present) {
      map['category_name'] = Variable<String>(categoryName.value);
    }
    if (taxesJson.present) {
      map['taxes_json'] = Variable<String>(taxesJson.value);
    }
    if (hasImage.present) {
      map['has_image'] = Variable<bool>(hasImage.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (writeDate.present) {
      map['write_date'] = Variable<String>(writeDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('productTmplId: $productTmplId, ')
          ..write('name: $name, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('listPrice: $listPrice, ')
          ..write('qtyAvailable: $qtyAvailable, ')
          ..write('uomName: $uomName, ')
          ..write('categoryId: $categoryId, ')
          ..write('categoryName: $categoryName, ')
          ..write('taxesJson: $taxesJson, ')
          ..write('hasImage: $hasImage, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('active: $active, ')
          ..write('writeDate: $writeDate')
          ..write(')'))
        .toString();
  }
}

class $PricelistsTable extends Pricelists
    with TableInfo<$PricelistsTable, Pricelist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PricelistsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _currencyNameMeta =
      const VerificationMeta('currencyName');
  @override
  late final GeneratedColumn<String> currencyName = GeneratedColumn<String>(
      'currency_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('COP'));
  static const VerificationMeta _itemsJsonMeta =
      const VerificationMeta('itemsJson');
  @override
  late final GeneratedColumn<String> itemsJson = GeneratedColumn<String>(
      'items_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  @override
  List<GeneratedColumn> get $columns => [id, name, currencyName, itemsJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pricelists';
  @override
  VerificationContext validateIntegrity(Insertable<Pricelist> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('currency_name')) {
      context.handle(
          _currencyNameMeta,
          currencyName.isAcceptableOrUnknown(
              data['currency_name']!, _currencyNameMeta));
    }
    if (data.containsKey('items_json')) {
      context.handle(_itemsJsonMeta,
          itemsJson.isAcceptableOrUnknown(data['items_json']!, _itemsJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pricelist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pricelist(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      currencyName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency_name'])!,
      itemsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}items_json'])!,
    );
  }

  @override
  $PricelistsTable createAlias(String alias) {
    return $PricelistsTable(attachedDatabase, alias);
  }
}

class Pricelist extends DataClass implements Insertable<Pricelist> {
  final int id;
  final String name;
  final String currencyName;
  final String itemsJson;
  const Pricelist(
      {required this.id,
      required this.name,
      required this.currencyName,
      required this.itemsJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['currency_name'] = Variable<String>(currencyName);
    map['items_json'] = Variable<String>(itemsJson);
    return map;
  }

  PricelistsCompanion toCompanion(bool nullToAbsent) {
    return PricelistsCompanion(
      id: Value(id),
      name: Value(name),
      currencyName: Value(currencyName),
      itemsJson: Value(itemsJson),
    );
  }

  factory Pricelist.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pricelist(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      currencyName: serializer.fromJson<String>(json['currencyName']),
      itemsJson: serializer.fromJson<String>(json['itemsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'currencyName': serializer.toJson<String>(currencyName),
      'itemsJson': serializer.toJson<String>(itemsJson),
    };
  }

  Pricelist copyWith(
          {int? id, String? name, String? currencyName, String? itemsJson}) =>
      Pricelist(
        id: id ?? this.id,
        name: name ?? this.name,
        currencyName: currencyName ?? this.currencyName,
        itemsJson: itemsJson ?? this.itemsJson,
      );
  Pricelist copyWithCompanion(PricelistsCompanion data) {
    return Pricelist(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      currencyName: data.currencyName.present
          ? data.currencyName.value
          : this.currencyName,
      itemsJson: data.itemsJson.present ? data.itemsJson.value : this.itemsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pricelist(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currencyName: $currencyName, ')
          ..write('itemsJson: $itemsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, currencyName, itemsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pricelist &&
          other.id == this.id &&
          other.name == this.name &&
          other.currencyName == this.currencyName &&
          other.itemsJson == this.itemsJson);
}

class PricelistsCompanion extends UpdateCompanion<Pricelist> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> currencyName;
  final Value<String> itemsJson;
  const PricelistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.currencyName = const Value.absent(),
    this.itemsJson = const Value.absent(),
  });
  PricelistsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.currencyName = const Value.absent(),
    this.itemsJson = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Pricelist> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? currencyName,
    Expression<String>? itemsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (currencyName != null) 'currency_name': currencyName,
      if (itemsJson != null) 'items_json': itemsJson,
    });
  }

  PricelistsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? currencyName,
      Value<String>? itemsJson}) {
    return PricelistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      currencyName: currencyName ?? this.currencyName,
      itemsJson: itemsJson ?? this.itemsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currencyName.present) {
      map['currency_name'] = Variable<String>(currencyName.value);
    }
    if (itemsJson.present) {
      map['items_json'] = Variable<String>(itemsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PricelistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('currencyName: $currencyName, ')
          ..write('itemsJson: $itemsJson')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _vatMeta = const VerificationMeta('vat');
  @override
  late final GeneratedColumn<String> vat = GeneratedColumn<String>(
      'vat', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _mobileMeta = const VerificationMeta('mobile');
  @override
  late final GeneratedColumn<String> mobile = GeneratedColumn<String>(
      'mobile', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _streetMeta = const VerificationMeta('street');
  @override
  late final GeneratedColumn<String> street = GeneratedColumn<String>(
      'street', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _pricelistIdMeta =
      const VerificationMeta('pricelistId');
  @override
  late final GeneratedColumn<int> pricelistId = GeneratedColumn<int>(
      'pricelist_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _paymentTermNameMeta =
      const VerificationMeta('paymentTermName');
  @override
  late final GeneratedColumn<String> paymentTermName = GeneratedColumn<String>(
      'payment_term_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
      'credit_limit', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _totalDueMeta =
      const VerificationMeta('totalDue');
  @override
  late final GeneratedColumn<double> totalDue = GeneratedColumn<double>(
      'total_due', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _overdueAmountMeta =
      const VerificationMeta('overdueAmount');
  @override
  late final GeneratedColumn<double> overdueAmount = GeneratedColumn<double>(
      'overdue_amount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _latitudeMeta =
      const VerificationMeta('latitude');
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
      'latitude', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _longitudeMeta =
      const VerificationMeta('longitude');
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
      'longitude', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
      'active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("active" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _writeDateMeta =
      const VerificationMeta('writeDate');
  @override
  late final GeneratedColumn<String> writeDate = GeneratedColumn<String>(
      'write_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        vat,
        phone,
        mobile,
        email,
        street,
        city,
        pricelistId,
        paymentTermName,
        creditLimit,
        totalDue,
        overdueAmount,
        latitude,
        longitude,
        active,
        writeDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(Insertable<Customer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('vat')) {
      context.handle(
          _vatMeta, vat.isAcceptableOrUnknown(data['vat']!, _vatMeta));
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('mobile')) {
      context.handle(_mobileMeta,
          mobile.isAcceptableOrUnknown(data['mobile']!, _mobileMeta));
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    }
    if (data.containsKey('street')) {
      context.handle(_streetMeta,
          street.isAcceptableOrUnknown(data['street']!, _streetMeta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('pricelist_id')) {
      context.handle(
          _pricelistIdMeta,
          pricelistId.isAcceptableOrUnknown(
              data['pricelist_id']!, _pricelistIdMeta));
    }
    if (data.containsKey('payment_term_name')) {
      context.handle(
          _paymentTermNameMeta,
          paymentTermName.isAcceptableOrUnknown(
              data['payment_term_name']!, _paymentTermNameMeta));
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
          _creditLimitMeta,
          creditLimit.isAcceptableOrUnknown(
              data['credit_limit']!, _creditLimitMeta));
    }
    if (data.containsKey('total_due')) {
      context.handle(_totalDueMeta,
          totalDue.isAcceptableOrUnknown(data['total_due']!, _totalDueMeta));
    }
    if (data.containsKey('overdue_amount')) {
      context.handle(
          _overdueAmountMeta,
          overdueAmount.isAcceptableOrUnknown(
              data['overdue_amount']!, _overdueAmountMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(_latitudeMeta,
          latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta));
    }
    if (data.containsKey('longitude')) {
      context.handle(_longitudeMeta,
          longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta));
    }
    if (data.containsKey('active')) {
      context.handle(_activeMeta,
          active.isAcceptableOrUnknown(data['active']!, _activeMeta));
    }
    if (data.containsKey('write_date')) {
      context.handle(_writeDateMeta,
          writeDate.isAcceptableOrUnknown(data['write_date']!, _writeDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      vat: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vat'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone'])!,
      mobile: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mobile'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      street: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}street'])!,
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city'])!,
      pricelistId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}pricelist_id']),
      paymentTermName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}payment_term_name'])!,
      creditLimit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit_limit'])!,
      totalDue: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_due'])!,
      overdueAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}overdue_amount'])!,
      latitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}latitude'])!,
      longitude: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}longitude'])!,
      active: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}active'])!,
      writeDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}write_date']),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final int id;
  final String name;
  final String vat;
  final String phone;
  final String mobile;
  final String email;
  final String street;
  final String city;
  final int? pricelistId;
  final String paymentTermName;
  final double creditLimit;
  final double totalDue;
  final double overdueAmount;
  final double latitude;
  final double longitude;
  final bool active;
  final String? writeDate;
  const Customer(
      {required this.id,
      required this.name,
      required this.vat,
      required this.phone,
      required this.mobile,
      required this.email,
      required this.street,
      required this.city,
      this.pricelistId,
      required this.paymentTermName,
      required this.creditLimit,
      required this.totalDue,
      required this.overdueAmount,
      required this.latitude,
      required this.longitude,
      required this.active,
      this.writeDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['vat'] = Variable<String>(vat);
    map['phone'] = Variable<String>(phone);
    map['mobile'] = Variable<String>(mobile);
    map['email'] = Variable<String>(email);
    map['street'] = Variable<String>(street);
    map['city'] = Variable<String>(city);
    if (!nullToAbsent || pricelistId != null) {
      map['pricelist_id'] = Variable<int>(pricelistId);
    }
    map['payment_term_name'] = Variable<String>(paymentTermName);
    map['credit_limit'] = Variable<double>(creditLimit);
    map['total_due'] = Variable<double>(totalDue);
    map['overdue_amount'] = Variable<double>(overdueAmount);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['active'] = Variable<bool>(active);
    if (!nullToAbsent || writeDate != null) {
      map['write_date'] = Variable<String>(writeDate);
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      name: Value(name),
      vat: Value(vat),
      phone: Value(phone),
      mobile: Value(mobile),
      email: Value(email),
      street: Value(street),
      city: Value(city),
      pricelistId: pricelistId == null && nullToAbsent
          ? const Value.absent()
          : Value(pricelistId),
      paymentTermName: Value(paymentTermName),
      creditLimit: Value(creditLimit),
      totalDue: Value(totalDue),
      overdueAmount: Value(overdueAmount),
      latitude: Value(latitude),
      longitude: Value(longitude),
      active: Value(active),
      writeDate: writeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(writeDate),
    );
  }

  factory Customer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      vat: serializer.fromJson<String>(json['vat']),
      phone: serializer.fromJson<String>(json['phone']),
      mobile: serializer.fromJson<String>(json['mobile']),
      email: serializer.fromJson<String>(json['email']),
      street: serializer.fromJson<String>(json['street']),
      city: serializer.fromJson<String>(json['city']),
      pricelistId: serializer.fromJson<int?>(json['pricelistId']),
      paymentTermName: serializer.fromJson<String>(json['paymentTermName']),
      creditLimit: serializer.fromJson<double>(json['creditLimit']),
      totalDue: serializer.fromJson<double>(json['totalDue']),
      overdueAmount: serializer.fromJson<double>(json['overdueAmount']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      active: serializer.fromJson<bool>(json['active']),
      writeDate: serializer.fromJson<String?>(json['writeDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'vat': serializer.toJson<String>(vat),
      'phone': serializer.toJson<String>(phone),
      'mobile': serializer.toJson<String>(mobile),
      'email': serializer.toJson<String>(email),
      'street': serializer.toJson<String>(street),
      'city': serializer.toJson<String>(city),
      'pricelistId': serializer.toJson<int?>(pricelistId),
      'paymentTermName': serializer.toJson<String>(paymentTermName),
      'creditLimit': serializer.toJson<double>(creditLimit),
      'totalDue': serializer.toJson<double>(totalDue),
      'overdueAmount': serializer.toJson<double>(overdueAmount),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'active': serializer.toJson<bool>(active),
      'writeDate': serializer.toJson<String?>(writeDate),
    };
  }

  Customer copyWith(
          {int? id,
          String? name,
          String? vat,
          String? phone,
          String? mobile,
          String? email,
          String? street,
          String? city,
          Value<int?> pricelistId = const Value.absent(),
          String? paymentTermName,
          double? creditLimit,
          double? totalDue,
          double? overdueAmount,
          double? latitude,
          double? longitude,
          bool? active,
          Value<String?> writeDate = const Value.absent()}) =>
      Customer(
        id: id ?? this.id,
        name: name ?? this.name,
        vat: vat ?? this.vat,
        phone: phone ?? this.phone,
        mobile: mobile ?? this.mobile,
        email: email ?? this.email,
        street: street ?? this.street,
        city: city ?? this.city,
        pricelistId: pricelistId.present ? pricelistId.value : this.pricelistId,
        paymentTermName: paymentTermName ?? this.paymentTermName,
        creditLimit: creditLimit ?? this.creditLimit,
        totalDue: totalDue ?? this.totalDue,
        overdueAmount: overdueAmount ?? this.overdueAmount,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        active: active ?? this.active,
        writeDate: writeDate.present ? writeDate.value : this.writeDate,
      );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      vat: data.vat.present ? data.vat.value : this.vat,
      phone: data.phone.present ? data.phone.value : this.phone,
      mobile: data.mobile.present ? data.mobile.value : this.mobile,
      email: data.email.present ? data.email.value : this.email,
      street: data.street.present ? data.street.value : this.street,
      city: data.city.present ? data.city.value : this.city,
      pricelistId:
          data.pricelistId.present ? data.pricelistId.value : this.pricelistId,
      paymentTermName: data.paymentTermName.present
          ? data.paymentTermName.value
          : this.paymentTermName,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      totalDue: data.totalDue.present ? data.totalDue.value : this.totalDue,
      overdueAmount: data.overdueAmount.present
          ? data.overdueAmount.value
          : this.overdueAmount,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      active: data.active.present ? data.active.value : this.active,
      writeDate: data.writeDate.present ? data.writeDate.value : this.writeDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('vat: $vat, ')
          ..write('phone: $phone, ')
          ..write('mobile: $mobile, ')
          ..write('email: $email, ')
          ..write('street: $street, ')
          ..write('city: $city, ')
          ..write('pricelistId: $pricelistId, ')
          ..write('paymentTermName: $paymentTermName, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('totalDue: $totalDue, ')
          ..write('overdueAmount: $overdueAmount, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('active: $active, ')
          ..write('writeDate: $writeDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      vat,
      phone,
      mobile,
      email,
      street,
      city,
      pricelistId,
      paymentTermName,
      creditLimit,
      totalDue,
      overdueAmount,
      latitude,
      longitude,
      active,
      writeDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.name == this.name &&
          other.vat == this.vat &&
          other.phone == this.phone &&
          other.mobile == this.mobile &&
          other.email == this.email &&
          other.street == this.street &&
          other.city == this.city &&
          other.pricelistId == this.pricelistId &&
          other.paymentTermName == this.paymentTermName &&
          other.creditLimit == this.creditLimit &&
          other.totalDue == this.totalDue &&
          other.overdueAmount == this.overdueAmount &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.active == this.active &&
          other.writeDate == this.writeDate);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> vat;
  final Value<String> phone;
  final Value<String> mobile;
  final Value<String> email;
  final Value<String> street;
  final Value<String> city;
  final Value<int?> pricelistId;
  final Value<String> paymentTermName;
  final Value<double> creditLimit;
  final Value<double> totalDue;
  final Value<double> overdueAmount;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<bool> active;
  final Value<String?> writeDate;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.vat = const Value.absent(),
    this.phone = const Value.absent(),
    this.mobile = const Value.absent(),
    this.email = const Value.absent(),
    this.street = const Value.absent(),
    this.city = const Value.absent(),
    this.pricelistId = const Value.absent(),
    this.paymentTermName = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.overdueAmount = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.active = const Value.absent(),
    this.writeDate = const Value.absent(),
  });
  CustomersCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.vat = const Value.absent(),
    this.phone = const Value.absent(),
    this.mobile = const Value.absent(),
    this.email = const Value.absent(),
    this.street = const Value.absent(),
    this.city = const Value.absent(),
    this.pricelistId = const Value.absent(),
    this.paymentTermName = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.overdueAmount = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.active = const Value.absent(),
    this.writeDate = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Customer> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? vat,
    Expression<String>? phone,
    Expression<String>? mobile,
    Expression<String>? email,
    Expression<String>? street,
    Expression<String>? city,
    Expression<int>? pricelistId,
    Expression<String>? paymentTermName,
    Expression<double>? creditLimit,
    Expression<double>? totalDue,
    Expression<double>? overdueAmount,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<bool>? active,
    Expression<String>? writeDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (vat != null) 'vat': vat,
      if (phone != null) 'phone': phone,
      if (mobile != null) 'mobile': mobile,
      if (email != null) 'email': email,
      if (street != null) 'street': street,
      if (city != null) 'city': city,
      if (pricelistId != null) 'pricelist_id': pricelistId,
      if (paymentTermName != null) 'payment_term_name': paymentTermName,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (totalDue != null) 'total_due': totalDue,
      if (overdueAmount != null) 'overdue_amount': overdueAmount,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (active != null) 'active': active,
      if (writeDate != null) 'write_date': writeDate,
    });
  }

  CustomersCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? vat,
      Value<String>? phone,
      Value<String>? mobile,
      Value<String>? email,
      Value<String>? street,
      Value<String>? city,
      Value<int?>? pricelistId,
      Value<String>? paymentTermName,
      Value<double>? creditLimit,
      Value<double>? totalDue,
      Value<double>? overdueAmount,
      Value<double>? latitude,
      Value<double>? longitude,
      Value<bool>? active,
      Value<String?>? writeDate}) {
    return CustomersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      vat: vat ?? this.vat,
      phone: phone ?? this.phone,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      street: street ?? this.street,
      city: city ?? this.city,
      pricelistId: pricelistId ?? this.pricelistId,
      paymentTermName: paymentTermName ?? this.paymentTermName,
      creditLimit: creditLimit ?? this.creditLimit,
      totalDue: totalDue ?? this.totalDue,
      overdueAmount: overdueAmount ?? this.overdueAmount,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      active: active ?? this.active,
      writeDate: writeDate ?? this.writeDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (vat.present) {
      map['vat'] = Variable<String>(vat.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (mobile.present) {
      map['mobile'] = Variable<String>(mobile.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (street.present) {
      map['street'] = Variable<String>(street.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (pricelistId.present) {
      map['pricelist_id'] = Variable<int>(pricelistId.value);
    }
    if (paymentTermName.present) {
      map['payment_term_name'] = Variable<String>(paymentTermName.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (totalDue.present) {
      map['total_due'] = Variable<double>(totalDue.value);
    }
    if (overdueAmount.present) {
      map['overdue_amount'] = Variable<double>(overdueAmount.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (writeDate.present) {
      map['write_date'] = Variable<String>(writeDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('vat: $vat, ')
          ..write('phone: $phone, ')
          ..write('mobile: $mobile, ')
          ..write('email: $email, ')
          ..write('street: $street, ')
          ..write('city: $city, ')
          ..write('pricelistId: $pricelistId, ')
          ..write('paymentTermName: $paymentTermName, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('totalDue: $totalDue, ')
          ..write('overdueAmount: $overdueAmount, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('active: $active, ')
          ..write('writeDate: $writeDate')
          ..write(')'))
        .toString();
  }
}

class $InvoicesTable extends Invoices with TableInfo<$InvoicesTable, Invoice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoicesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _partnerIdMeta =
      const VerificationMeta('partnerId');
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
      'partner_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _invoiceDateMeta =
      const VerificationMeta('invoiceDate');
  @override
  late final GeneratedColumn<String> invoiceDate = GeneratedColumn<String>(
      'invoice_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _invoiceDateDueMeta =
      const VerificationMeta('invoiceDateDue');
  @override
  late final GeneratedColumn<String> invoiceDateDue = GeneratedColumn<String>(
      'invoice_date_due', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _amountTotalMeta =
      const VerificationMeta('amountTotal');
  @override
  late final GeneratedColumn<double> amountTotal = GeneratedColumn<double>(
      'amount_total', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _amountResidualMeta =
      const VerificationMeta('amountResidual');
  @override
  late final GeneratedColumn<double> amountResidual = GeneratedColumn<double>(
      'amount_residual', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _daysOverdueMeta =
      const VerificationMeta('daysOverdue');
  @override
  late final GeneratedColumn<int> daysOverdue = GeneratedColumn<int>(
      'days_overdue', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('not_paid'));
  static const VerificationMeta _writeDateMeta =
      const VerificationMeta('writeDate');
  @override
  late final GeneratedColumn<String> writeDate = GeneratedColumn<String>(
      'write_date', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        partnerId,
        invoiceDate,
        invoiceDateDue,
        amountTotal,
        amountResidual,
        daysOverdue,
        state,
        writeDate
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoices';
  @override
  VerificationContext validateIntegrity(Insertable<Invoice> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('partner_id')) {
      context.handle(_partnerIdMeta,
          partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta));
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('invoice_date')) {
      context.handle(
          _invoiceDateMeta,
          invoiceDate.isAcceptableOrUnknown(
              data['invoice_date']!, _invoiceDateMeta));
    }
    if (data.containsKey('invoice_date_due')) {
      context.handle(
          _invoiceDateDueMeta,
          invoiceDateDue.isAcceptableOrUnknown(
              data['invoice_date_due']!, _invoiceDateDueMeta));
    }
    if (data.containsKey('amount_total')) {
      context.handle(
          _amountTotalMeta,
          amountTotal.isAcceptableOrUnknown(
              data['amount_total']!, _amountTotalMeta));
    }
    if (data.containsKey('amount_residual')) {
      context.handle(
          _amountResidualMeta,
          amountResidual.isAcceptableOrUnknown(
              data['amount_residual']!, _amountResidualMeta));
    }
    if (data.containsKey('days_overdue')) {
      context.handle(
          _daysOverdueMeta,
          daysOverdue.isAcceptableOrUnknown(
              data['days_overdue']!, _daysOverdueMeta));
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('write_date')) {
      context.handle(_writeDateMeta,
          writeDate.isAcceptableOrUnknown(data['write_date']!, _writeDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Invoice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Invoice(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      partnerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partner_id'])!,
      invoiceDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}invoice_date']),
      invoiceDateDue: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}invoice_date_due']),
      amountTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount_total'])!,
      amountResidual: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}amount_residual'])!,
      daysOverdue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}days_overdue'])!,
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      writeDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}write_date']),
    );
  }

  @override
  $InvoicesTable createAlias(String alias) {
    return $InvoicesTable(attachedDatabase, alias);
  }
}

class Invoice extends DataClass implements Insertable<Invoice> {
  final int id;
  final String name;
  final int partnerId;
  final String? invoiceDate;
  final String? invoiceDateDue;
  final double amountTotal;
  final double amountResidual;
  final int daysOverdue;
  final String state;
  final String? writeDate;
  const Invoice(
      {required this.id,
      required this.name,
      required this.partnerId,
      this.invoiceDate,
      this.invoiceDateDue,
      required this.amountTotal,
      required this.amountResidual,
      required this.daysOverdue,
      required this.state,
      this.writeDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['partner_id'] = Variable<int>(partnerId);
    if (!nullToAbsent || invoiceDate != null) {
      map['invoice_date'] = Variable<String>(invoiceDate);
    }
    if (!nullToAbsent || invoiceDateDue != null) {
      map['invoice_date_due'] = Variable<String>(invoiceDateDue);
    }
    map['amount_total'] = Variable<double>(amountTotal);
    map['amount_residual'] = Variable<double>(amountResidual);
    map['days_overdue'] = Variable<int>(daysOverdue);
    map['state'] = Variable<String>(state);
    if (!nullToAbsent || writeDate != null) {
      map['write_date'] = Variable<String>(writeDate);
    }
    return map;
  }

  InvoicesCompanion toCompanion(bool nullToAbsent) {
    return InvoicesCompanion(
      id: Value(id),
      name: Value(name),
      partnerId: Value(partnerId),
      invoiceDate: invoiceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceDate),
      invoiceDateDue: invoiceDateDue == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceDateDue),
      amountTotal: Value(amountTotal),
      amountResidual: Value(amountResidual),
      daysOverdue: Value(daysOverdue),
      state: Value(state),
      writeDate: writeDate == null && nullToAbsent
          ? const Value.absent()
          : Value(writeDate),
    );
  }

  factory Invoice.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Invoice(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      invoiceDate: serializer.fromJson<String?>(json['invoiceDate']),
      invoiceDateDue: serializer.fromJson<String?>(json['invoiceDateDue']),
      amountTotal: serializer.fromJson<double>(json['amountTotal']),
      amountResidual: serializer.fromJson<double>(json['amountResidual']),
      daysOverdue: serializer.fromJson<int>(json['daysOverdue']),
      state: serializer.fromJson<String>(json['state']),
      writeDate: serializer.fromJson<String?>(json['writeDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'partnerId': serializer.toJson<int>(partnerId),
      'invoiceDate': serializer.toJson<String?>(invoiceDate),
      'invoiceDateDue': serializer.toJson<String?>(invoiceDateDue),
      'amountTotal': serializer.toJson<double>(amountTotal),
      'amountResidual': serializer.toJson<double>(amountResidual),
      'daysOverdue': serializer.toJson<int>(daysOverdue),
      'state': serializer.toJson<String>(state),
      'writeDate': serializer.toJson<String?>(writeDate),
    };
  }

  Invoice copyWith(
          {int? id,
          String? name,
          int? partnerId,
          Value<String?> invoiceDate = const Value.absent(),
          Value<String?> invoiceDateDue = const Value.absent(),
          double? amountTotal,
          double? amountResidual,
          int? daysOverdue,
          String? state,
          Value<String?> writeDate = const Value.absent()}) =>
      Invoice(
        id: id ?? this.id,
        name: name ?? this.name,
        partnerId: partnerId ?? this.partnerId,
        invoiceDate: invoiceDate.present ? invoiceDate.value : this.invoiceDate,
        invoiceDateDue:
            invoiceDateDue.present ? invoiceDateDue.value : this.invoiceDateDue,
        amountTotal: amountTotal ?? this.amountTotal,
        amountResidual: amountResidual ?? this.amountResidual,
        daysOverdue: daysOverdue ?? this.daysOverdue,
        state: state ?? this.state,
        writeDate: writeDate.present ? writeDate.value : this.writeDate,
      );
  Invoice copyWithCompanion(InvoicesCompanion data) {
    return Invoice(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      invoiceDate:
          data.invoiceDate.present ? data.invoiceDate.value : this.invoiceDate,
      invoiceDateDue: data.invoiceDateDue.present
          ? data.invoiceDateDue.value
          : this.invoiceDateDue,
      amountTotal:
          data.amountTotal.present ? data.amountTotal.value : this.amountTotal,
      amountResidual: data.amountResidual.present
          ? data.amountResidual.value
          : this.amountResidual,
      daysOverdue:
          data.daysOverdue.present ? data.daysOverdue.value : this.daysOverdue,
      state: data.state.present ? data.state.value : this.state,
      writeDate: data.writeDate.present ? data.writeDate.value : this.writeDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Invoice(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('partnerId: $partnerId, ')
          ..write('invoiceDate: $invoiceDate, ')
          ..write('invoiceDateDue: $invoiceDateDue, ')
          ..write('amountTotal: $amountTotal, ')
          ..write('amountResidual: $amountResidual, ')
          ..write('daysOverdue: $daysOverdue, ')
          ..write('state: $state, ')
          ..write('writeDate: $writeDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      partnerId,
      invoiceDate,
      invoiceDateDue,
      amountTotal,
      amountResidual,
      daysOverdue,
      state,
      writeDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Invoice &&
          other.id == this.id &&
          other.name == this.name &&
          other.partnerId == this.partnerId &&
          other.invoiceDate == this.invoiceDate &&
          other.invoiceDateDue == this.invoiceDateDue &&
          other.amountTotal == this.amountTotal &&
          other.amountResidual == this.amountResidual &&
          other.daysOverdue == this.daysOverdue &&
          other.state == this.state &&
          other.writeDate == this.writeDate);
}

class InvoicesCompanion extends UpdateCompanion<Invoice> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> partnerId;
  final Value<String?> invoiceDate;
  final Value<String?> invoiceDateDue;
  final Value<double> amountTotal;
  final Value<double> amountResidual;
  final Value<int> daysOverdue;
  final Value<String> state;
  final Value<String?> writeDate;
  const InvoicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.invoiceDate = const Value.absent(),
    this.invoiceDateDue = const Value.absent(),
    this.amountTotal = const Value.absent(),
    this.amountResidual = const Value.absent(),
    this.daysOverdue = const Value.absent(),
    this.state = const Value.absent(),
    this.writeDate = const Value.absent(),
  });
  InvoicesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int partnerId,
    this.invoiceDate = const Value.absent(),
    this.invoiceDateDue = const Value.absent(),
    this.amountTotal = const Value.absent(),
    this.amountResidual = const Value.absent(),
    this.daysOverdue = const Value.absent(),
    this.state = const Value.absent(),
    this.writeDate = const Value.absent(),
  })  : name = Value(name),
        partnerId = Value(partnerId);
  static Insertable<Invoice> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? partnerId,
    Expression<String>? invoiceDate,
    Expression<String>? invoiceDateDue,
    Expression<double>? amountTotal,
    Expression<double>? amountResidual,
    Expression<int>? daysOverdue,
    Expression<String>? state,
    Expression<String>? writeDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (partnerId != null) 'partner_id': partnerId,
      if (invoiceDate != null) 'invoice_date': invoiceDate,
      if (invoiceDateDue != null) 'invoice_date_due': invoiceDateDue,
      if (amountTotal != null) 'amount_total': amountTotal,
      if (amountResidual != null) 'amount_residual': amountResidual,
      if (daysOverdue != null) 'days_overdue': daysOverdue,
      if (state != null) 'state': state,
      if (writeDate != null) 'write_date': writeDate,
    });
  }

  InvoicesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<int>? partnerId,
      Value<String?>? invoiceDate,
      Value<String?>? invoiceDateDue,
      Value<double>? amountTotal,
      Value<double>? amountResidual,
      Value<int>? daysOverdue,
      Value<String>? state,
      Value<String?>? writeDate}) {
    return InvoicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      partnerId: partnerId ?? this.partnerId,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      invoiceDateDue: invoiceDateDue ?? this.invoiceDateDue,
      amountTotal: amountTotal ?? this.amountTotal,
      amountResidual: amountResidual ?? this.amountResidual,
      daysOverdue: daysOverdue ?? this.daysOverdue,
      state: state ?? this.state,
      writeDate: writeDate ?? this.writeDate,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (invoiceDate.present) {
      map['invoice_date'] = Variable<String>(invoiceDate.value);
    }
    if (invoiceDateDue.present) {
      map['invoice_date_due'] = Variable<String>(invoiceDateDue.value);
    }
    if (amountTotal.present) {
      map['amount_total'] = Variable<double>(amountTotal.value);
    }
    if (amountResidual.present) {
      map['amount_residual'] = Variable<double>(amountResidual.value);
    }
    if (daysOverdue.present) {
      map['days_overdue'] = Variable<int>(daysOverdue.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (writeDate.present) {
      map['write_date'] = Variable<String>(writeDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('partnerId: $partnerId, ')
          ..write('invoiceDate: $invoiceDate, ')
          ..write('invoiceDateDue: $invoiceDateDue, ')
          ..write('amountTotal: $amountTotal, ')
          ..write('amountResidual: $amountResidual, ')
          ..write('daysOverdue: $daysOverdue, ')
          ..write('state: $state, ')
          ..write('writeDate: $writeDate')
          ..write(')'))
        .toString();
  }
}

class $VisitConceptsTable extends VisitConcepts
    with TableInfo<$VisitConceptsTable, VisitConcept> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisitConceptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _actionTypeMeta =
      const VerificationMeta('actionType');
  @override
  late final GeneratedColumn<String> actionType = GeneratedColumn<String>(
      'action_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('note'));
  static const VerificationMeta _requiresPhotoMeta =
      const VerificationMeta('requiresPhoto');
  @override
  late final GeneratedColumn<bool> requiresPhoto = GeneratedColumn<bool>(
      'requires_photo', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("requires_photo" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _requiresNotesMeta =
      const VerificationMeta('requiresNotes');
  @override
  late final GeneratedColumn<bool> requiresNotes = GeneratedColumn<bool>(
      'requires_notes', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("requires_notes" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sequenceMeta =
      const VerificationMeta('sequence');
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
      'sequence', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(10));
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
      'active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("active" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, actionType, requiresPhoto, requiresNotes, sequence, active];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'visit_concepts';
  @override
  VerificationContext validateIntegrity(Insertable<VisitConcept> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('action_type')) {
      context.handle(
          _actionTypeMeta,
          actionType.isAcceptableOrUnknown(
              data['action_type']!, _actionTypeMeta));
    }
    if (data.containsKey('requires_photo')) {
      context.handle(
          _requiresPhotoMeta,
          requiresPhoto.isAcceptableOrUnknown(
              data['requires_photo']!, _requiresPhotoMeta));
    }
    if (data.containsKey('requires_notes')) {
      context.handle(
          _requiresNotesMeta,
          requiresNotes.isAcceptableOrUnknown(
              data['requires_notes']!, _requiresNotesMeta));
    }
    if (data.containsKey('sequence')) {
      context.handle(_sequenceMeta,
          sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta));
    }
    if (data.containsKey('active')) {
      context.handle(_activeMeta,
          active.isAcceptableOrUnknown(data['active']!, _activeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisitConcept map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisitConcept(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      actionType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}action_type'])!,
      requiresPhoto: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}requires_photo'])!,
      requiresNotes: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}requires_notes'])!,
      sequence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sequence'])!,
      active: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}active'])!,
    );
  }

  @override
  $VisitConceptsTable createAlias(String alias) {
    return $VisitConceptsTable(attachedDatabase, alias);
  }
}

class VisitConcept extends DataClass implements Insertable<VisitConcept> {
  final int id;
  final String name;
  final String actionType;
  final bool requiresPhoto;
  final bool requiresNotes;
  final int sequence;
  final bool active;
  const VisitConcept(
      {required this.id,
      required this.name,
      required this.actionType,
      required this.requiresPhoto,
      required this.requiresNotes,
      required this.sequence,
      required this.active});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['action_type'] = Variable<String>(actionType);
    map['requires_photo'] = Variable<bool>(requiresPhoto);
    map['requires_notes'] = Variable<bool>(requiresNotes);
    map['sequence'] = Variable<int>(sequence);
    map['active'] = Variable<bool>(active);
    return map;
  }

  VisitConceptsCompanion toCompanion(bool nullToAbsent) {
    return VisitConceptsCompanion(
      id: Value(id),
      name: Value(name),
      actionType: Value(actionType),
      requiresPhoto: Value(requiresPhoto),
      requiresNotes: Value(requiresNotes),
      sequence: Value(sequence),
      active: Value(active),
    );
  }

  factory VisitConcept.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisitConcept(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      actionType: serializer.fromJson<String>(json['actionType']),
      requiresPhoto: serializer.fromJson<bool>(json['requiresPhoto']),
      requiresNotes: serializer.fromJson<bool>(json['requiresNotes']),
      sequence: serializer.fromJson<int>(json['sequence']),
      active: serializer.fromJson<bool>(json['active']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'actionType': serializer.toJson<String>(actionType),
      'requiresPhoto': serializer.toJson<bool>(requiresPhoto),
      'requiresNotes': serializer.toJson<bool>(requiresNotes),
      'sequence': serializer.toJson<int>(sequence),
      'active': serializer.toJson<bool>(active),
    };
  }

  VisitConcept copyWith(
          {int? id,
          String? name,
          String? actionType,
          bool? requiresPhoto,
          bool? requiresNotes,
          int? sequence,
          bool? active}) =>
      VisitConcept(
        id: id ?? this.id,
        name: name ?? this.name,
        actionType: actionType ?? this.actionType,
        requiresPhoto: requiresPhoto ?? this.requiresPhoto,
        requiresNotes: requiresNotes ?? this.requiresNotes,
        sequence: sequence ?? this.sequence,
        active: active ?? this.active,
      );
  VisitConcept copyWithCompanion(VisitConceptsCompanion data) {
    return VisitConcept(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      actionType:
          data.actionType.present ? data.actionType.value : this.actionType,
      requiresPhoto: data.requiresPhoto.present
          ? data.requiresPhoto.value
          : this.requiresPhoto,
      requiresNotes: data.requiresNotes.present
          ? data.requiresNotes.value
          : this.requiresNotes,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      active: data.active.present ? data.active.value : this.active,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisitConcept(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('actionType: $actionType, ')
          ..write('requiresPhoto: $requiresPhoto, ')
          ..write('requiresNotes: $requiresNotes, ')
          ..write('sequence: $sequence, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, actionType, requiresPhoto, requiresNotes, sequence, active);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisitConcept &&
          other.id == this.id &&
          other.name == this.name &&
          other.actionType == this.actionType &&
          other.requiresPhoto == this.requiresPhoto &&
          other.requiresNotes == this.requiresNotes &&
          other.sequence == this.sequence &&
          other.active == this.active);
}

class VisitConceptsCompanion extends UpdateCompanion<VisitConcept> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> actionType;
  final Value<bool> requiresPhoto;
  final Value<bool> requiresNotes;
  final Value<int> sequence;
  final Value<bool> active;
  const VisitConceptsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.actionType = const Value.absent(),
    this.requiresPhoto = const Value.absent(),
    this.requiresNotes = const Value.absent(),
    this.sequence = const Value.absent(),
    this.active = const Value.absent(),
  });
  VisitConceptsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.actionType = const Value.absent(),
    this.requiresPhoto = const Value.absent(),
    this.requiresNotes = const Value.absent(),
    this.sequence = const Value.absent(),
    this.active = const Value.absent(),
  }) : name = Value(name);
  static Insertable<VisitConcept> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? actionType,
    Expression<bool>? requiresPhoto,
    Expression<bool>? requiresNotes,
    Expression<int>? sequence,
    Expression<bool>? active,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (actionType != null) 'action_type': actionType,
      if (requiresPhoto != null) 'requires_photo': requiresPhoto,
      if (requiresNotes != null) 'requires_notes': requiresNotes,
      if (sequence != null) 'sequence': sequence,
      if (active != null) 'active': active,
    });
  }

  VisitConceptsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? actionType,
      Value<bool>? requiresPhoto,
      Value<bool>? requiresNotes,
      Value<int>? sequence,
      Value<bool>? active}) {
    return VisitConceptsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      actionType: actionType ?? this.actionType,
      requiresPhoto: requiresPhoto ?? this.requiresPhoto,
      requiresNotes: requiresNotes ?? this.requiresNotes,
      sequence: sequence ?? this.sequence,
      active: active ?? this.active,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (actionType.present) {
      map['action_type'] = Variable<String>(actionType.value);
    }
    if (requiresPhoto.present) {
      map['requires_photo'] = Variable<bool>(requiresPhoto.value);
    }
    if (requiresNotes.present) {
      map['requires_notes'] = Variable<bool>(requiresNotes.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisitConceptsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('actionType: $actionType, ')
          ..write('requiresPhoto: $requiresPhoto, ')
          ..write('requiresNotes: $requiresNotes, ')
          ..write('sequence: $sequence, ')
          ..write('active: $active')
          ..write(')'))
        .toString();
  }
}

class $PaymentMethodsTable extends PaymentMethods
    with TableInfo<$PaymentMethodsTable, PaymentMethod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentMethodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('cash'));
  @override
  List<GeneratedColumn> get $columns => [id, name, type];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_methods';
  @override
  VerificationContext validateIntegrity(Insertable<PaymentMethod> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentMethod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentMethod(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
    );
  }

  @override
  $PaymentMethodsTable createAlias(String alias) {
    return $PaymentMethodsTable(attachedDatabase, alias);
  }
}

class PaymentMethod extends DataClass implements Insertable<PaymentMethod> {
  final int id;
  final String name;
  final String type;
  const PaymentMethod(
      {required this.id, required this.name, required this.type});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    return map;
  }

  PaymentMethodsCompanion toCompanion(bool nullToAbsent) {
    return PaymentMethodsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
    );
  }

  factory PaymentMethod.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentMethod(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
    };
  }

  PaymentMethod copyWith({int? id, String? name, String? type}) =>
      PaymentMethod(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
      );
  PaymentMethod copyWithCompanion(PaymentMethodsCompanion data) {
    return PaymentMethod(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentMethod(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentMethod &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type);
}

class PaymentMethodsCompanion extends UpdateCompanion<PaymentMethod> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  const PaymentMethodsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
  });
  PaymentMethodsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.type = const Value.absent(),
  }) : name = Value(name);
  static Insertable<PaymentMethod> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
    });
  }

  PaymentMethodsCompanion copyWith(
      {Value<int>? id, Value<String>? name, Value<String>? type}) {
    return PaymentMethodsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentMethodsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type')
          ..write(')'))
        .toString();
  }
}

class $RouteStopsTable extends RouteStops
    with TableInfo<$RouteStopsTable, RouteStop> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RouteStopsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _routeIdMeta =
      const VerificationMeta('routeId');
  @override
  late final GeneratedColumn<int> routeId = GeneratedColumn<int>(
      'route_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _routeNameMeta =
      const VerificationMeta('routeName');
  @override
  late final GeneratedColumn<String> routeName = GeneratedColumn<String>(
      'route_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dayOfWeekMeta =
      const VerificationMeta('dayOfWeek');
  @override
  late final GeneratedColumn<int> dayOfWeek = GeneratedColumn<int>(
      'day_of_week', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sequenceMeta =
      const VerificationMeta('sequence');
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
      'sequence', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _partnerIdMeta =
      const VerificationMeta('partnerId');
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
      'partner_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns =>
      [id, routeId, routeName, dayOfWeek, sequence, partnerId, notes];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'route_stops';
  @override
  VerificationContext validateIntegrity(Insertable<RouteStop> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('route_id')) {
      context.handle(_routeIdMeta,
          routeId.isAcceptableOrUnknown(data['route_id']!, _routeIdMeta));
    } else if (isInserting) {
      context.missing(_routeIdMeta);
    }
    if (data.containsKey('route_name')) {
      context.handle(_routeNameMeta,
          routeName.isAcceptableOrUnknown(data['route_name']!, _routeNameMeta));
    } else if (isInserting) {
      context.missing(_routeNameMeta);
    }
    if (data.containsKey('day_of_week')) {
      context.handle(
          _dayOfWeekMeta,
          dayOfWeek.isAcceptableOrUnknown(
              data['day_of_week']!, _dayOfWeekMeta));
    } else if (isInserting) {
      context.missing(_dayOfWeekMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(_sequenceMeta,
          sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta));
    }
    if (data.containsKey('partner_id')) {
      context.handle(_partnerIdMeta,
          partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta));
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RouteStop map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RouteStop(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      routeId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}route_id'])!,
      routeName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}route_name'])!,
      dayOfWeek: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}day_of_week'])!,
      sequence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sequence'])!,
      partnerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partner_id'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
    );
  }

  @override
  $RouteStopsTable createAlias(String alias) {
    return $RouteStopsTable(attachedDatabase, alias);
  }
}

class RouteStop extends DataClass implements Insertable<RouteStop> {
  final int id;
  final int routeId;
  final String routeName;
  final int dayOfWeek;
  final int sequence;
  final int partnerId;
  final String notes;
  const RouteStop(
      {required this.id,
      required this.routeId,
      required this.routeName,
      required this.dayOfWeek,
      required this.sequence,
      required this.partnerId,
      required this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['route_id'] = Variable<int>(routeId);
    map['route_name'] = Variable<String>(routeName);
    map['day_of_week'] = Variable<int>(dayOfWeek);
    map['sequence'] = Variable<int>(sequence);
    map['partner_id'] = Variable<int>(partnerId);
    map['notes'] = Variable<String>(notes);
    return map;
  }

  RouteStopsCompanion toCompanion(bool nullToAbsent) {
    return RouteStopsCompanion(
      id: Value(id),
      routeId: Value(routeId),
      routeName: Value(routeName),
      dayOfWeek: Value(dayOfWeek),
      sequence: Value(sequence),
      partnerId: Value(partnerId),
      notes: Value(notes),
    );
  }

  factory RouteStop.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RouteStop(
      id: serializer.fromJson<int>(json['id']),
      routeId: serializer.fromJson<int>(json['routeId']),
      routeName: serializer.fromJson<String>(json['routeName']),
      dayOfWeek: serializer.fromJson<int>(json['dayOfWeek']),
      sequence: serializer.fromJson<int>(json['sequence']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'routeId': serializer.toJson<int>(routeId),
      'routeName': serializer.toJson<String>(routeName),
      'dayOfWeek': serializer.toJson<int>(dayOfWeek),
      'sequence': serializer.toJson<int>(sequence),
      'partnerId': serializer.toJson<int>(partnerId),
      'notes': serializer.toJson<String>(notes),
    };
  }

  RouteStop copyWith(
          {int? id,
          int? routeId,
          String? routeName,
          int? dayOfWeek,
          int? sequence,
          int? partnerId,
          String? notes}) =>
      RouteStop(
        id: id ?? this.id,
        routeId: routeId ?? this.routeId,
        routeName: routeName ?? this.routeName,
        dayOfWeek: dayOfWeek ?? this.dayOfWeek,
        sequence: sequence ?? this.sequence,
        partnerId: partnerId ?? this.partnerId,
        notes: notes ?? this.notes,
      );
  RouteStop copyWithCompanion(RouteStopsCompanion data) {
    return RouteStop(
      id: data.id.present ? data.id.value : this.id,
      routeId: data.routeId.present ? data.routeId.value : this.routeId,
      routeName: data.routeName.present ? data.routeName.value : this.routeName,
      dayOfWeek: data.dayOfWeek.present ? data.dayOfWeek.value : this.dayOfWeek,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RouteStop(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('routeName: $routeName, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('sequence: $sequence, ')
          ..write('partnerId: $partnerId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, routeId, routeName, dayOfWeek, sequence, partnerId, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RouteStop &&
          other.id == this.id &&
          other.routeId == this.routeId &&
          other.routeName == this.routeName &&
          other.dayOfWeek == this.dayOfWeek &&
          other.sequence == this.sequence &&
          other.partnerId == this.partnerId &&
          other.notes == this.notes);
}

class RouteStopsCompanion extends UpdateCompanion<RouteStop> {
  final Value<int> id;
  final Value<int> routeId;
  final Value<String> routeName;
  final Value<int> dayOfWeek;
  final Value<int> sequence;
  final Value<int> partnerId;
  final Value<String> notes;
  const RouteStopsCompanion({
    this.id = const Value.absent(),
    this.routeId = const Value.absent(),
    this.routeName = const Value.absent(),
    this.dayOfWeek = const Value.absent(),
    this.sequence = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.notes = const Value.absent(),
  });
  RouteStopsCompanion.insert({
    this.id = const Value.absent(),
    required int routeId,
    required String routeName,
    required int dayOfWeek,
    this.sequence = const Value.absent(),
    required int partnerId,
    this.notes = const Value.absent(),
  })  : routeId = Value(routeId),
        routeName = Value(routeName),
        dayOfWeek = Value(dayOfWeek),
        partnerId = Value(partnerId);
  static Insertable<RouteStop> custom({
    Expression<int>? id,
    Expression<int>? routeId,
    Expression<String>? routeName,
    Expression<int>? dayOfWeek,
    Expression<int>? sequence,
    Expression<int>? partnerId,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (routeId != null) 'route_id': routeId,
      if (routeName != null) 'route_name': routeName,
      if (dayOfWeek != null) 'day_of_week': dayOfWeek,
      if (sequence != null) 'sequence': sequence,
      if (partnerId != null) 'partner_id': partnerId,
      if (notes != null) 'notes': notes,
    });
  }

  RouteStopsCompanion copyWith(
      {Value<int>? id,
      Value<int>? routeId,
      Value<String>? routeName,
      Value<int>? dayOfWeek,
      Value<int>? sequence,
      Value<int>? partnerId,
      Value<String>? notes}) {
    return RouteStopsCompanion(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      routeName: routeName ?? this.routeName,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      sequence: sequence ?? this.sequence,
      partnerId: partnerId ?? this.partnerId,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (routeId.present) {
      map['route_id'] = Variable<int>(routeId.value);
    }
    if (routeName.present) {
      map['route_name'] = Variable<String>(routeName.value);
    }
    if (dayOfWeek.present) {
      map['day_of_week'] = Variable<int>(dayOfWeek.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RouteStopsCompanion(')
          ..write('id: $id, ')
          ..write('routeId: $routeId, ')
          ..write('routeName: $routeName, ')
          ..write('dayOfWeek: $dayOfWeek, ')
          ..write('sequence: $sequence, ')
          ..write('partnerId: $partnerId, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $OrderHistoryTable extends OrderHistory
    with TableInfo<$OrderHistoryTable, OrderHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrderHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _partnerIdMeta =
      const VerificationMeta('partnerId');
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
      'partner_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dateOrderMeta =
      const VerificationMeta('dateOrder');
  @override
  late final GeneratedColumn<String> dateOrder = GeneratedColumn<String>(
      'date_order', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('sale'));
  static const VerificationMeta _stateLabelMeta =
      const VerificationMeta('stateLabel');
  @override
  late final GeneratedColumn<String> stateLabel = GeneratedColumn<String>(
      'state_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Confirmado'));
  static const VerificationMeta _amountTotalMeta =
      const VerificationMeta('amountTotal');
  @override
  late final GeneratedColumn<double> amountTotal = GeneratedColumn<double>(
      'amount_total', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _linesJsonMeta =
      const VerificationMeta('linesJson');
  @override
  late final GeneratedColumn<String> linesJson = GeneratedColumn<String>(
      'lines_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('[]'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        partnerId,
        name,
        dateOrder,
        state,
        stateLabel,
        amountTotal,
        linesJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'order_history';
  @override
  VerificationContext validateIntegrity(Insertable<OrderHistoryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('partner_id')) {
      context.handle(_partnerIdMeta,
          partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta));
    } else if (isInserting) {
      context.missing(_partnerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('date_order')) {
      context.handle(_dateOrderMeta,
          dateOrder.isAcceptableOrUnknown(data['date_order']!, _dateOrderMeta));
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('state_label')) {
      context.handle(
          _stateLabelMeta,
          stateLabel.isAcceptableOrUnknown(
              data['state_label']!, _stateLabelMeta));
    }
    if (data.containsKey('amount_total')) {
      context.handle(
          _amountTotalMeta,
          amountTotal.isAcceptableOrUnknown(
              data['amount_total']!, _amountTotalMeta));
    }
    if (data.containsKey('lines_json')) {
      context.handle(_linesJsonMeta,
          linesJson.isAcceptableOrUnknown(data['lines_json']!, _linesJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderHistoryData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      partnerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partner_id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      dateOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_order']),
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      stateLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state_label'])!,
      amountTotal: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount_total'])!,
      linesJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lines_json'])!,
    );
  }

  @override
  $OrderHistoryTable createAlias(String alias) {
    return $OrderHistoryTable(attachedDatabase, alias);
  }
}

class OrderHistoryData extends DataClass
    implements Insertable<OrderHistoryData> {
  final int id;
  final int partnerId;
  final String name;
  final String? dateOrder;
  final String state;
  final String stateLabel;
  final double amountTotal;
  final String linesJson;
  const OrderHistoryData(
      {required this.id,
      required this.partnerId,
      required this.name,
      this.dateOrder,
      required this.state,
      required this.stateLabel,
      required this.amountTotal,
      required this.linesJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['partner_id'] = Variable<int>(partnerId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || dateOrder != null) {
      map['date_order'] = Variable<String>(dateOrder);
    }
    map['state'] = Variable<String>(state);
    map['state_label'] = Variable<String>(stateLabel);
    map['amount_total'] = Variable<double>(amountTotal);
    map['lines_json'] = Variable<String>(linesJson);
    return map;
  }

  OrderHistoryCompanion toCompanion(bool nullToAbsent) {
    return OrderHistoryCompanion(
      id: Value(id),
      partnerId: Value(partnerId),
      name: Value(name),
      dateOrder: dateOrder == null && nullToAbsent
          ? const Value.absent()
          : Value(dateOrder),
      state: Value(state),
      stateLabel: Value(stateLabel),
      amountTotal: Value(amountTotal),
      linesJson: Value(linesJson),
    );
  }

  factory OrderHistoryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderHistoryData(
      id: serializer.fromJson<int>(json['id']),
      partnerId: serializer.fromJson<int>(json['partnerId']),
      name: serializer.fromJson<String>(json['name']),
      dateOrder: serializer.fromJson<String?>(json['dateOrder']),
      state: serializer.fromJson<String>(json['state']),
      stateLabel: serializer.fromJson<String>(json['stateLabel']),
      amountTotal: serializer.fromJson<double>(json['amountTotal']),
      linesJson: serializer.fromJson<String>(json['linesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'partnerId': serializer.toJson<int>(partnerId),
      'name': serializer.toJson<String>(name),
      'dateOrder': serializer.toJson<String?>(dateOrder),
      'state': serializer.toJson<String>(state),
      'stateLabel': serializer.toJson<String>(stateLabel),
      'amountTotal': serializer.toJson<double>(amountTotal),
      'linesJson': serializer.toJson<String>(linesJson),
    };
  }

  OrderHistoryData copyWith(
          {int? id,
          int? partnerId,
          String? name,
          Value<String?> dateOrder = const Value.absent(),
          String? state,
          String? stateLabel,
          double? amountTotal,
          String? linesJson}) =>
      OrderHistoryData(
        id: id ?? this.id,
        partnerId: partnerId ?? this.partnerId,
        name: name ?? this.name,
        dateOrder: dateOrder.present ? dateOrder.value : this.dateOrder,
        state: state ?? this.state,
        stateLabel: stateLabel ?? this.stateLabel,
        amountTotal: amountTotal ?? this.amountTotal,
        linesJson: linesJson ?? this.linesJson,
      );
  OrderHistoryData copyWithCompanion(OrderHistoryCompanion data) {
    return OrderHistoryData(
      id: data.id.present ? data.id.value : this.id,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      name: data.name.present ? data.name.value : this.name,
      dateOrder: data.dateOrder.present ? data.dateOrder.value : this.dateOrder,
      state: data.state.present ? data.state.value : this.state,
      stateLabel:
          data.stateLabel.present ? data.stateLabel.value : this.stateLabel,
      amountTotal:
          data.amountTotal.present ? data.amountTotal.value : this.amountTotal,
      linesJson: data.linesJson.present ? data.linesJson.value : this.linesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderHistoryData(')
          ..write('id: $id, ')
          ..write('partnerId: $partnerId, ')
          ..write('name: $name, ')
          ..write('dateOrder: $dateOrder, ')
          ..write('state: $state, ')
          ..write('stateLabel: $stateLabel, ')
          ..write('amountTotal: $amountTotal, ')
          ..write('linesJson: $linesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, partnerId, name, dateOrder, state,
      stateLabel, amountTotal, linesJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderHistoryData &&
          other.id == this.id &&
          other.partnerId == this.partnerId &&
          other.name == this.name &&
          other.dateOrder == this.dateOrder &&
          other.state == this.state &&
          other.stateLabel == this.stateLabel &&
          other.amountTotal == this.amountTotal &&
          other.linesJson == this.linesJson);
}

class OrderHistoryCompanion extends UpdateCompanion<OrderHistoryData> {
  final Value<int> id;
  final Value<int> partnerId;
  final Value<String> name;
  final Value<String?> dateOrder;
  final Value<String> state;
  final Value<String> stateLabel;
  final Value<double> amountTotal;
  final Value<String> linesJson;
  const OrderHistoryCompanion({
    this.id = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.name = const Value.absent(),
    this.dateOrder = const Value.absent(),
    this.state = const Value.absent(),
    this.stateLabel = const Value.absent(),
    this.amountTotal = const Value.absent(),
    this.linesJson = const Value.absent(),
  });
  OrderHistoryCompanion.insert({
    this.id = const Value.absent(),
    required int partnerId,
    required String name,
    this.dateOrder = const Value.absent(),
    this.state = const Value.absent(),
    this.stateLabel = const Value.absent(),
    this.amountTotal = const Value.absent(),
    this.linesJson = const Value.absent(),
  })  : partnerId = Value(partnerId),
        name = Value(name);
  static Insertable<OrderHistoryData> custom({
    Expression<int>? id,
    Expression<int>? partnerId,
    Expression<String>? name,
    Expression<String>? dateOrder,
    Expression<String>? state,
    Expression<String>? stateLabel,
    Expression<double>? amountTotal,
    Expression<String>? linesJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (partnerId != null) 'partner_id': partnerId,
      if (name != null) 'name': name,
      if (dateOrder != null) 'date_order': dateOrder,
      if (state != null) 'state': state,
      if (stateLabel != null) 'state_label': stateLabel,
      if (amountTotal != null) 'amount_total': amountTotal,
      if (linesJson != null) 'lines_json': linesJson,
    });
  }

  OrderHistoryCompanion copyWith(
      {Value<int>? id,
      Value<int>? partnerId,
      Value<String>? name,
      Value<String?>? dateOrder,
      Value<String>? state,
      Value<String>? stateLabel,
      Value<double>? amountTotal,
      Value<String>? linesJson}) {
    return OrderHistoryCompanion(
      id: id ?? this.id,
      partnerId: partnerId ?? this.partnerId,
      name: name ?? this.name,
      dateOrder: dateOrder ?? this.dateOrder,
      state: state ?? this.state,
      stateLabel: stateLabel ?? this.stateLabel,
      amountTotal: amountTotal ?? this.amountTotal,
      linesJson: linesJson ?? this.linesJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dateOrder.present) {
      map['date_order'] = Variable<String>(dateOrder.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (stateLabel.present) {
      map['state_label'] = Variable<String>(stateLabel.value);
    }
    if (amountTotal.present) {
      map['amount_total'] = Variable<double>(amountTotal.value);
    }
    if (linesJson.present) {
      map['lines_json'] = Variable<String>(linesJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrderHistoryCompanion(')
          ..write('id: $id, ')
          ..write('partnerId: $partnerId, ')
          ..write('name: $name, ')
          ..write('dateOrder: $dateOrder, ')
          ..write('state: $state, ')
          ..write('stateLabel: $stateLabel, ')
          ..write('amountTotal: $amountTotal, ')
          ..write('linesJson: $linesJson')
          ..write(')'))
        .toString();
  }
}

class $OutboxQueueTable extends OutboxQueue
    with TableInfo<$OutboxQueueTable, OutboxQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _clientUuidMeta =
      const VerificationMeta('clientUuid');
  @override
  late final GeneratedColumn<String> clientUuid = GeneratedColumn<String>(
      'client_uuid', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _summaryTitleMeta =
      const VerificationMeta('summaryTitle');
  @override
  late final GeneratedColumn<String> summaryTitle = GeneratedColumn<String>(
      'summary_title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _dependsOnUuidMeta =
      const VerificationMeta('dependsOnUuid');
  @override
  late final GeneratedColumn<String> dependsOnUuid = GeneratedColumn<String>(
      'depends_on_uuid', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _remoteIdMeta =
      const VerificationMeta('remoteId');
  @override
  late final GeneratedColumn<int> remoteId = GeneratedColumn<int>(
      'remote_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        clientUuid,
        entityType,
        summaryTitle,
        dependsOnUuid,
        payloadJson,
        status,
        remoteId,
        lastError,
        attempts,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_queue';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_uuid')) {
      context.handle(
          _clientUuidMeta,
          clientUuid.isAcceptableOrUnknown(
              data['client_uuid']!, _clientUuidMeta));
    } else if (isInserting) {
      context.missing(_clientUuidMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('summary_title')) {
      context.handle(
          _summaryTitleMeta,
          summaryTitle.isAcceptableOrUnknown(
              data['summary_title']!, _summaryTitleMeta));
    }
    if (data.containsKey('depends_on_uuid')) {
      context.handle(
          _dependsOnUuidMeta,
          dependsOnUuid.isAcceptableOrUnknown(
              data['depends_on_uuid']!, _dependsOnUuidMeta));
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('remote_id')) {
      context.handle(_remoteIdMeta,
          remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      clientUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}client_uuid'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      summaryTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}summary_title'])!,
      dependsOnUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}depends_on_uuid']),
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      remoteId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}remote_id']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $OutboxQueueTable createAlias(String alias) {
    return $OutboxQueueTable(attachedDatabase, alias);
  }
}

class OutboxQueueData extends DataClass implements Insertable<OutboxQueueData> {
  final int id;
  final String clientUuid;
  final String entityType;
  final String summaryTitle;
  final String? dependsOnUuid;
  final String payloadJson;
  final String status;
  final int? remoteId;
  final String? lastError;
  final int attempts;
  final DateTime createdAt;
  final DateTime updatedAt;
  const OutboxQueueData(
      {required this.id,
      required this.clientUuid,
      required this.entityType,
      required this.summaryTitle,
      this.dependsOnUuid,
      required this.payloadJson,
      required this.status,
      this.remoteId,
      this.lastError,
      required this.attempts,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_uuid'] = Variable<String>(clientUuid);
    map['entity_type'] = Variable<String>(entityType);
    map['summary_title'] = Variable<String>(summaryTitle);
    if (!nullToAbsent || dependsOnUuid != null) {
      map['depends_on_uuid'] = Variable<String>(dependsOnUuid);
    }
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || remoteId != null) {
      map['remote_id'] = Variable<int>(remoteId);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['attempts'] = Variable<int>(attempts);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OutboxQueueCompanion toCompanion(bool nullToAbsent) {
    return OutboxQueueCompanion(
      id: Value(id),
      clientUuid: Value(clientUuid),
      entityType: Value(entityType),
      summaryTitle: Value(summaryTitle),
      dependsOnUuid: dependsOnUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(dependsOnUuid),
      payloadJson: Value(payloadJson),
      status: Value(status),
      remoteId: remoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteId),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      attempts: Value(attempts),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory OutboxQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxQueueData(
      id: serializer.fromJson<int>(json['id']),
      clientUuid: serializer.fromJson<String>(json['clientUuid']),
      entityType: serializer.fromJson<String>(json['entityType']),
      summaryTitle: serializer.fromJson<String>(json['summaryTitle']),
      dependsOnUuid: serializer.fromJson<String?>(json['dependsOnUuid']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      remoteId: serializer.fromJson<int?>(json['remoteId']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      attempts: serializer.fromJson<int>(json['attempts']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientUuid': serializer.toJson<String>(clientUuid),
      'entityType': serializer.toJson<String>(entityType),
      'summaryTitle': serializer.toJson<String>(summaryTitle),
      'dependsOnUuid': serializer.toJson<String?>(dependsOnUuid),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'remoteId': serializer.toJson<int?>(remoteId),
      'lastError': serializer.toJson<String?>(lastError),
      'attempts': serializer.toJson<int>(attempts),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OutboxQueueData copyWith(
          {int? id,
          String? clientUuid,
          String? entityType,
          String? summaryTitle,
          Value<String?> dependsOnUuid = const Value.absent(),
          String? payloadJson,
          String? status,
          Value<int?> remoteId = const Value.absent(),
          Value<String?> lastError = const Value.absent(),
          int? attempts,
          DateTime? createdAt,
          DateTime? updatedAt}) =>
      OutboxQueueData(
        id: id ?? this.id,
        clientUuid: clientUuid ?? this.clientUuid,
        entityType: entityType ?? this.entityType,
        summaryTitle: summaryTitle ?? this.summaryTitle,
        dependsOnUuid:
            dependsOnUuid.present ? dependsOnUuid.value : this.dependsOnUuid,
        payloadJson: payloadJson ?? this.payloadJson,
        status: status ?? this.status,
        remoteId: remoteId.present ? remoteId.value : this.remoteId,
        lastError: lastError.present ? lastError.value : this.lastError,
        attempts: attempts ?? this.attempts,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  OutboxQueueData copyWithCompanion(OutboxQueueCompanion data) {
    return OutboxQueueData(
      id: data.id.present ? data.id.value : this.id,
      clientUuid:
          data.clientUuid.present ? data.clientUuid.value : this.clientUuid,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      summaryTitle: data.summaryTitle.present
          ? data.summaryTitle.value
          : this.summaryTitle,
      dependsOnUuid: data.dependsOnUuid.present
          ? data.dependsOnUuid.value
          : this.dependsOnUuid,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxQueueData(')
          ..write('id: $id, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('entityType: $entityType, ')
          ..write('summaryTitle: $summaryTitle, ')
          ..write('dependsOnUuid: $dependsOnUuid, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('remoteId: $remoteId, ')
          ..write('lastError: $lastError, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      clientUuid,
      entityType,
      summaryTitle,
      dependsOnUuid,
      payloadJson,
      status,
      remoteId,
      lastError,
      attempts,
      createdAt,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxQueueData &&
          other.id == this.id &&
          other.clientUuid == this.clientUuid &&
          other.entityType == this.entityType &&
          other.summaryTitle == this.summaryTitle &&
          other.dependsOnUuid == this.dependsOnUuid &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.remoteId == this.remoteId &&
          other.lastError == this.lastError &&
          other.attempts == this.attempts &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class OutboxQueueCompanion extends UpdateCompanion<OutboxQueueData> {
  final Value<int> id;
  final Value<String> clientUuid;
  final Value<String> entityType;
  final Value<String> summaryTitle;
  final Value<String?> dependsOnUuid;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int?> remoteId;
  final Value<String?> lastError;
  final Value<int> attempts;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const OutboxQueueCompanion({
    this.id = const Value.absent(),
    this.clientUuid = const Value.absent(),
    this.entityType = const Value.absent(),
    this.summaryTitle = const Value.absent(),
    this.dependsOnUuid = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.lastError = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  OutboxQueueCompanion.insert({
    this.id = const Value.absent(),
    required String clientUuid,
    required String entityType,
    this.summaryTitle = const Value.absent(),
    this.dependsOnUuid = const Value.absent(),
    required String payloadJson,
    this.status = const Value.absent(),
    this.remoteId = const Value.absent(),
    this.lastError = const Value.absent(),
    this.attempts = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  })  : clientUuid = Value(clientUuid),
        entityType = Value(entityType),
        payloadJson = Value(payloadJson);
  static Insertable<OutboxQueueData> custom({
    Expression<int>? id,
    Expression<String>? clientUuid,
    Expression<String>? entityType,
    Expression<String>? summaryTitle,
    Expression<String>? dependsOnUuid,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? remoteId,
    Expression<String>? lastError,
    Expression<int>? attempts,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientUuid != null) 'client_uuid': clientUuid,
      if (entityType != null) 'entity_type': entityType,
      if (summaryTitle != null) 'summary_title': summaryTitle,
      if (dependsOnUuid != null) 'depends_on_uuid': dependsOnUuid,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (remoteId != null) 'remote_id': remoteId,
      if (lastError != null) 'last_error': lastError,
      if (attempts != null) 'attempts': attempts,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  OutboxQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? clientUuid,
      Value<String>? entityType,
      Value<String>? summaryTitle,
      Value<String?>? dependsOnUuid,
      Value<String>? payloadJson,
      Value<String>? status,
      Value<int?>? remoteId,
      Value<String?>? lastError,
      Value<int>? attempts,
      Value<DateTime>? createdAt,
      Value<DateTime>? updatedAt}) {
    return OutboxQueueCompanion(
      id: id ?? this.id,
      clientUuid: clientUuid ?? this.clientUuid,
      entityType: entityType ?? this.entityType,
      summaryTitle: summaryTitle ?? this.summaryTitle,
      dependsOnUuid: dependsOnUuid ?? this.dependsOnUuid,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      remoteId: remoteId ?? this.remoteId,
      lastError: lastError ?? this.lastError,
      attempts: attempts ?? this.attempts,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientUuid.present) {
      map['client_uuid'] = Variable<String>(clientUuid.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (summaryTitle.present) {
      map['summary_title'] = Variable<String>(summaryTitle.value);
    }
    if (dependsOnUuid.present) {
      map['depends_on_uuid'] = Variable<String>(dependsOnUuid.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (remoteId.present) {
      map['remote_id'] = Variable<int>(remoteId.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxQueueCompanion(')
          ..write('id: $id, ')
          ..write('clientUuid: $clientUuid, ')
          ..write('entityType: $entityType, ')
          ..write('summaryTitle: $summaryTitle, ')
          ..write('dependsOnUuid: $dependsOnUuid, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('remoteId: $remoteId, ')
          ..write('lastError: $lastError, ')
          ..write('attempts: $attempts, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $SyncMetadataTable extends SyncMetadata
    with TableInfo<$SyncMetadataTable, SyncMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _entityKeyMeta =
      const VerificationMeta('entityKey');
  @override
  late final GeneratedColumn<String> entityKey = GeneratedColumn<String>(
      'entity_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastSyncedAtMeta =
      const VerificationMeta('lastSyncedAt');
  @override
  late final GeneratedColumn<String> lastSyncedAt = GeneratedColumn<String>(
      'last_synced_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _lastCountMeta =
      const VerificationMeta('lastCount');
  @override
  late final GeneratedColumn<int> lastCount = GeneratedColumn<int>(
      'last_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [entityKey, lastSyncedAt, lastCount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_metadata';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMetadataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('entity_key')) {
      context.handle(_entityKeyMeta,
          entityKey.isAcceptableOrUnknown(data['entity_key']!, _entityKeyMeta));
    } else if (isInserting) {
      context.missing(_entityKeyMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
          _lastSyncedAtMeta,
          lastSyncedAt.isAcceptableOrUnknown(
              data['last_synced_at']!, _lastSyncedAtMeta));
    }
    if (data.containsKey('last_count')) {
      context.handle(_lastCountMeta,
          lastCount.isAcceptableOrUnknown(data['last_count']!, _lastCountMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {entityKey};
  @override
  SyncMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMetadataData(
      entityKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_key'])!,
      lastSyncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_synced_at']),
      lastCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}last_count'])!,
    );
  }

  @override
  $SyncMetadataTable createAlias(String alias) {
    return $SyncMetadataTable(attachedDatabase, alias);
  }
}

class SyncMetadataData extends DataClass
    implements Insertable<SyncMetadataData> {
  final String entityKey;
  final String? lastSyncedAt;
  final int lastCount;
  const SyncMetadataData(
      {required this.entityKey, this.lastSyncedAt, required this.lastCount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['entity_key'] = Variable<String>(entityKey);
    if (!nullToAbsent || lastSyncedAt != null) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt);
    }
    map['last_count'] = Variable<int>(lastCount);
    return map;
  }

  SyncMetadataCompanion toCompanion(bool nullToAbsent) {
    return SyncMetadataCompanion(
      entityKey: Value(entityKey),
      lastSyncedAt: lastSyncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSyncedAt),
      lastCount: Value(lastCount),
    );
  }

  factory SyncMetadataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMetadataData(
      entityKey: serializer.fromJson<String>(json['entityKey']),
      lastSyncedAt: serializer.fromJson<String?>(json['lastSyncedAt']),
      lastCount: serializer.fromJson<int>(json['lastCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'entityKey': serializer.toJson<String>(entityKey),
      'lastSyncedAt': serializer.toJson<String?>(lastSyncedAt),
      'lastCount': serializer.toJson<int>(lastCount),
    };
  }

  SyncMetadataData copyWith(
          {String? entityKey,
          Value<String?> lastSyncedAt = const Value.absent(),
          int? lastCount}) =>
      SyncMetadataData(
        entityKey: entityKey ?? this.entityKey,
        lastSyncedAt:
            lastSyncedAt.present ? lastSyncedAt.value : this.lastSyncedAt,
        lastCount: lastCount ?? this.lastCount,
      );
  SyncMetadataData copyWithCompanion(SyncMetadataCompanion data) {
    return SyncMetadataData(
      entityKey: data.entityKey.present ? data.entityKey.value : this.entityKey,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      lastCount: data.lastCount.present ? data.lastCount.value : this.lastCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataData(')
          ..write('entityKey: $entityKey, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastCount: $lastCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(entityKey, lastSyncedAt, lastCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMetadataData &&
          other.entityKey == this.entityKey &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.lastCount == this.lastCount);
}

class SyncMetadataCompanion extends UpdateCompanion<SyncMetadataData> {
  final Value<String> entityKey;
  final Value<String?> lastSyncedAt;
  final Value<int> lastCount;
  final Value<int> rowid;
  const SyncMetadataCompanion({
    this.entityKey = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.lastCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMetadataCompanion.insert({
    required String entityKey,
    this.lastSyncedAt = const Value.absent(),
    this.lastCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : entityKey = Value(entityKey);
  static Insertable<SyncMetadataData> custom({
    Expression<String>? entityKey,
    Expression<String>? lastSyncedAt,
    Expression<int>? lastCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (entityKey != null) 'entity_key': entityKey,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (lastCount != null) 'last_count': lastCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMetadataCompanion copyWith(
      {Value<String>? entityKey,
      Value<String?>? lastSyncedAt,
      Value<int>? lastCount,
      Value<int>? rowid}) {
    return SyncMetadataCompanion(
      entityKey: entityKey ?? this.entityKey,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastCount: lastCount ?? this.lastCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (entityKey.present) {
      map['entity_key'] = Variable<String>(entityKey.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<String>(lastSyncedAt.value);
    }
    if (lastCount.present) {
      map['last_count'] = Variable<int>(lastCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMetadataCompanion(')
          ..write('entityKey: $entityKey, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('lastCount: $lastCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoreCartsTable extends StoreCarts
    with TableInfo<$StoreCartsTable, StoreCart> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreCartsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localUuidMeta =
      const VerificationMeta('localUuid');
  @override
  late final GeneratedColumn<String> localUuid = GeneratedColumn<String>(
      'local_uuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _partnerIdMeta =
      const VerificationMeta('partnerId');
  @override
  late final GeneratedColumn<int> partnerId = GeneratedColumn<int>(
      'partner_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _partnerNameMeta =
      const VerificationMeta('partnerName');
  @override
  late final GeneratedColumn<String> partnerName = GeneratedColumn<String>(
      'partner_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Consumidor Final'));
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('active'));
  static const VerificationMeta _odooOrderNameMeta =
      const VerificationMeta('odooOrderName');
  @override
  late final GeneratedColumn<String> odooOrderName = GeneratedColumn<String>(
      'odoo_order_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _odooOrderIdMeta =
      const VerificationMeta('odooOrderId');
  @override
  late final GeneratedColumn<int> odooOrderId = GeneratedColumn<int>(
      'odoo_order_id', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _totalAmountMeta =
      const VerificationMeta('totalAmount');
  @override
  late final GeneratedColumn<double> totalAmount = GeneratedColumn<double>(
      'total_amount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        localUuid,
        label,
        partnerId,
        partnerName,
        startedAt,
        status,
        odooOrderName,
        odooOrderId,
        totalAmount,
        note,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_carts';
  @override
  VerificationContext validateIntegrity(Insertable<StoreCart> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_uuid')) {
      context.handle(_localUuidMeta,
          localUuid.isAcceptableOrUnknown(data['local_uuid']!, _localUuidMeta));
    } else if (isInserting) {
      context.missing(_localUuidMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('partner_id')) {
      context.handle(_partnerIdMeta,
          partnerId.isAcceptableOrUnknown(data['partner_id']!, _partnerIdMeta));
    }
    if (data.containsKey('partner_name')) {
      context.handle(
          _partnerNameMeta,
          partnerName.isAcceptableOrUnknown(
              data['partner_name']!, _partnerNameMeta));
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('odoo_order_name')) {
      context.handle(
          _odooOrderNameMeta,
          odooOrderName.isAcceptableOrUnknown(
              data['odoo_order_name']!, _odooOrderNameMeta));
    }
    if (data.containsKey('odoo_order_id')) {
      context.handle(
          _odooOrderIdMeta,
          odooOrderId.isAcceptableOrUnknown(
              data['odoo_order_id']!, _odooOrderIdMeta));
    }
    if (data.containsKey('total_amount')) {
      context.handle(
          _totalAmountMeta,
          totalAmount.isAcceptableOrUnknown(
              data['total_amount']!, _totalAmountMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localUuid};
  @override
  StoreCart map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreCart(
      localUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}local_uuid'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      partnerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}partner_id']),
      partnerName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}partner_name'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      odooOrderName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}odoo_order_name']),
      odooOrderId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}odoo_order_id']),
      totalAmount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_amount'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $StoreCartsTable createAlias(String alias) {
    return $StoreCartsTable(attachedDatabase, alias);
  }
}

class StoreCart extends DataClass implements Insertable<StoreCart> {
  final String localUuid;
  final String label;
  final int? partnerId;
  final String partnerName;
  final DateTime startedAt;
  final String status;
  final String? odooOrderName;
  final int? odooOrderId;
  final double totalAmount;
  final String note;
  final DateTime updatedAt;
  const StoreCart(
      {required this.localUuid,
      required this.label,
      this.partnerId,
      required this.partnerName,
      required this.startedAt,
      required this.status,
      this.odooOrderName,
      this.odooOrderId,
      required this.totalAmount,
      required this.note,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_uuid'] = Variable<String>(localUuid);
    map['label'] = Variable<String>(label);
    if (!nullToAbsent || partnerId != null) {
      map['partner_id'] = Variable<int>(partnerId);
    }
    map['partner_name'] = Variable<String>(partnerName);
    map['started_at'] = Variable<DateTime>(startedAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || odooOrderName != null) {
      map['odoo_order_name'] = Variable<String>(odooOrderName);
    }
    if (!nullToAbsent || odooOrderId != null) {
      map['odoo_order_id'] = Variable<int>(odooOrderId);
    }
    map['total_amount'] = Variable<double>(totalAmount);
    map['note'] = Variable<String>(note);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  StoreCartsCompanion toCompanion(bool nullToAbsent) {
    return StoreCartsCompanion(
      localUuid: Value(localUuid),
      label: Value(label),
      partnerId: partnerId == null && nullToAbsent
          ? const Value.absent()
          : Value(partnerId),
      partnerName: Value(partnerName),
      startedAt: Value(startedAt),
      status: Value(status),
      odooOrderName: odooOrderName == null && nullToAbsent
          ? const Value.absent()
          : Value(odooOrderName),
      odooOrderId: odooOrderId == null && nullToAbsent
          ? const Value.absent()
          : Value(odooOrderId),
      totalAmount: Value(totalAmount),
      note: Value(note),
      updatedAt: Value(updatedAt),
    );
  }

  factory StoreCart.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreCart(
      localUuid: serializer.fromJson<String>(json['localUuid']),
      label: serializer.fromJson<String>(json['label']),
      partnerId: serializer.fromJson<int?>(json['partnerId']),
      partnerName: serializer.fromJson<String>(json['partnerName']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      status: serializer.fromJson<String>(json['status']),
      odooOrderName: serializer.fromJson<String?>(json['odooOrderName']),
      odooOrderId: serializer.fromJson<int?>(json['odooOrderId']),
      totalAmount: serializer.fromJson<double>(json['totalAmount']),
      note: serializer.fromJson<String>(json['note']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localUuid': serializer.toJson<String>(localUuid),
      'label': serializer.toJson<String>(label),
      'partnerId': serializer.toJson<int?>(partnerId),
      'partnerName': serializer.toJson<String>(partnerName),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'status': serializer.toJson<String>(status),
      'odooOrderName': serializer.toJson<String?>(odooOrderName),
      'odooOrderId': serializer.toJson<int?>(odooOrderId),
      'totalAmount': serializer.toJson<double>(totalAmount),
      'note': serializer.toJson<String>(note),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  StoreCart copyWith(
          {String? localUuid,
          String? label,
          Value<int?> partnerId = const Value.absent(),
          String? partnerName,
          DateTime? startedAt,
          String? status,
          Value<String?> odooOrderName = const Value.absent(),
          Value<int?> odooOrderId = const Value.absent(),
          double? totalAmount,
          String? note,
          DateTime? updatedAt}) =>
      StoreCart(
        localUuid: localUuid ?? this.localUuid,
        label: label ?? this.label,
        partnerId: partnerId.present ? partnerId.value : this.partnerId,
        partnerName: partnerName ?? this.partnerName,
        startedAt: startedAt ?? this.startedAt,
        status: status ?? this.status,
        odooOrderName:
            odooOrderName.present ? odooOrderName.value : this.odooOrderName,
        odooOrderId: odooOrderId.present ? odooOrderId.value : this.odooOrderId,
        totalAmount: totalAmount ?? this.totalAmount,
        note: note ?? this.note,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  StoreCart copyWithCompanion(StoreCartsCompanion data) {
    return StoreCart(
      localUuid: data.localUuid.present ? data.localUuid.value : this.localUuid,
      label: data.label.present ? data.label.value : this.label,
      partnerId: data.partnerId.present ? data.partnerId.value : this.partnerId,
      partnerName:
          data.partnerName.present ? data.partnerName.value : this.partnerName,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      status: data.status.present ? data.status.value : this.status,
      odooOrderName: data.odooOrderName.present
          ? data.odooOrderName.value
          : this.odooOrderName,
      odooOrderId:
          data.odooOrderId.present ? data.odooOrderId.value : this.odooOrderId,
      totalAmount:
          data.totalAmount.present ? data.totalAmount.value : this.totalAmount,
      note: data.note.present ? data.note.value : this.note,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreCart(')
          ..write('localUuid: $localUuid, ')
          ..write('label: $label, ')
          ..write('partnerId: $partnerId, ')
          ..write('partnerName: $partnerName, ')
          ..write('startedAt: $startedAt, ')
          ..write('status: $status, ')
          ..write('odooOrderName: $odooOrderName, ')
          ..write('odooOrderId: $odooOrderId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      localUuid,
      label,
      partnerId,
      partnerName,
      startedAt,
      status,
      odooOrderName,
      odooOrderId,
      totalAmount,
      note,
      updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreCart &&
          other.localUuid == this.localUuid &&
          other.label == this.label &&
          other.partnerId == this.partnerId &&
          other.partnerName == this.partnerName &&
          other.startedAt == this.startedAt &&
          other.status == this.status &&
          other.odooOrderName == this.odooOrderName &&
          other.odooOrderId == this.odooOrderId &&
          other.totalAmount == this.totalAmount &&
          other.note == this.note &&
          other.updatedAt == this.updatedAt);
}

class StoreCartsCompanion extends UpdateCompanion<StoreCart> {
  final Value<String> localUuid;
  final Value<String> label;
  final Value<int?> partnerId;
  final Value<String> partnerName;
  final Value<DateTime> startedAt;
  final Value<String> status;
  final Value<String?> odooOrderName;
  final Value<int?> odooOrderId;
  final Value<double> totalAmount;
  final Value<String> note;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const StoreCartsCompanion({
    this.localUuid = const Value.absent(),
    this.label = const Value.absent(),
    this.partnerId = const Value.absent(),
    this.partnerName = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.odooOrderName = const Value.absent(),
    this.odooOrderId = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoreCartsCompanion.insert({
    required String localUuid,
    required String label,
    this.partnerId = const Value.absent(),
    this.partnerName = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.status = const Value.absent(),
    this.odooOrderName = const Value.absent(),
    this.odooOrderId = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.note = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : localUuid = Value(localUuid),
        label = Value(label);
  static Insertable<StoreCart> custom({
    Expression<String>? localUuid,
    Expression<String>? label,
    Expression<int>? partnerId,
    Expression<String>? partnerName,
    Expression<DateTime>? startedAt,
    Expression<String>? status,
    Expression<String>? odooOrderName,
    Expression<int>? odooOrderId,
    Expression<double>? totalAmount,
    Expression<String>? note,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (localUuid != null) 'local_uuid': localUuid,
      if (label != null) 'label': label,
      if (partnerId != null) 'partner_id': partnerId,
      if (partnerName != null) 'partner_name': partnerName,
      if (startedAt != null) 'started_at': startedAt,
      if (status != null) 'status': status,
      if (odooOrderName != null) 'odoo_order_name': odooOrderName,
      if (odooOrderId != null) 'odoo_order_id': odooOrderId,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (note != null) 'note': note,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoreCartsCompanion copyWith(
      {Value<String>? localUuid,
      Value<String>? label,
      Value<int?>? partnerId,
      Value<String>? partnerName,
      Value<DateTime>? startedAt,
      Value<String>? status,
      Value<String?>? odooOrderName,
      Value<int?>? odooOrderId,
      Value<double>? totalAmount,
      Value<String>? note,
      Value<DateTime>? updatedAt,
      Value<int>? rowid}) {
    return StoreCartsCompanion(
      localUuid: localUuid ?? this.localUuid,
      label: label ?? this.label,
      partnerId: partnerId ?? this.partnerId,
      partnerName: partnerName ?? this.partnerName,
      startedAt: startedAt ?? this.startedAt,
      status: status ?? this.status,
      odooOrderName: odooOrderName ?? this.odooOrderName,
      odooOrderId: odooOrderId ?? this.odooOrderId,
      totalAmount: totalAmount ?? this.totalAmount,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localUuid.present) {
      map['local_uuid'] = Variable<String>(localUuid.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (partnerId.present) {
      map['partner_id'] = Variable<int>(partnerId.value);
    }
    if (partnerName.present) {
      map['partner_name'] = Variable<String>(partnerName.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (odooOrderName.present) {
      map['odoo_order_name'] = Variable<String>(odooOrderName.value);
    }
    if (odooOrderId.present) {
      map['odoo_order_id'] = Variable<int>(odooOrderId.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<double>(totalAmount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreCartsCompanion(')
          ..write('localUuid: $localUuid, ')
          ..write('label: $label, ')
          ..write('partnerId: $partnerId, ')
          ..write('partnerName: $partnerName, ')
          ..write('startedAt: $startedAt, ')
          ..write('status: $status, ')
          ..write('odooOrderName: $odooOrderName, ')
          ..write('odooOrderId: $odooOrderId, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('note: $note, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoreCartLinesTable extends StoreCartLines
    with TableInfo<$StoreCartLinesTable, StoreCartLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoreCartLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _cartUuidMeta =
      const VerificationMeta('cartUuid');
  @override
  late final GeneratedColumn<String> cartUuid = GeneratedColumn<String>(
      'cart_uuid', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _productIdMeta =
      const VerificationMeta('productId');
  @override
  late final GeneratedColumn<int> productId = GeneratedColumn<int>(
      'product_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _productNameMeta =
      const VerificationMeta('productName');
  @override
  late final GeneratedColumn<String> productName = GeneratedColumn<String>(
      'product_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _defaultCodeMeta =
      const VerificationMeta('defaultCode');
  @override
  late final GeneratedColumn<String> defaultCode = GeneratedColumn<String>(
      'default_code', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(1.0));
  static const VerificationMeta _unitPriceMeta =
      const VerificationMeta('unitPrice');
  @override
  late final GeneratedColumn<double> unitPrice = GeneratedColumn<double>(
      'unit_price', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _discountMeta =
      const VerificationMeta('discount');
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
      'discount', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _taxPercentMeta =
      const VerificationMeta('taxPercent');
  @override
  late final GeneratedColumn<double> taxPercent = GeneratedColumn<double>(
      'tax_percent', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        cartUuid,
        productId,
        productName,
        defaultCode,
        barcode,
        quantity,
        unitPrice,
        discount,
        taxPercent
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'store_cart_lines';
  @override
  VerificationContext validateIntegrity(Insertable<StoreCartLine> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cart_uuid')) {
      context.handle(_cartUuidMeta,
          cartUuid.isAcceptableOrUnknown(data['cart_uuid']!, _cartUuidMeta));
    } else if (isInserting) {
      context.missing(_cartUuidMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta,
          productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('product_name')) {
      context.handle(
          _productNameMeta,
          productName.isAcceptableOrUnknown(
              data['product_name']!, _productNameMeta));
    } else if (isInserting) {
      context.missing(_productNameMeta);
    }
    if (data.containsKey('default_code')) {
      context.handle(
          _defaultCodeMeta,
          defaultCode.isAcceptableOrUnknown(
              data['default_code']!, _defaultCodeMeta));
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    }
    if (data.containsKey('unit_price')) {
      context.handle(_unitPriceMeta,
          unitPrice.isAcceptableOrUnknown(data['unit_price']!, _unitPriceMeta));
    }
    if (data.containsKey('discount')) {
      context.handle(_discountMeta,
          discount.isAcceptableOrUnknown(data['discount']!, _discountMeta));
    }
    if (data.containsKey('tax_percent')) {
      context.handle(
          _taxPercentMeta,
          taxPercent.isAcceptableOrUnknown(
              data['tax_percent']!, _taxPercentMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoreCartLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoreCartLine(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cartUuid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cart_uuid'])!,
      productId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}product_id'])!,
      productName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}product_name'])!,
      defaultCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}default_code'])!,
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unitPrice: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}unit_price'])!,
      discount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}discount'])!,
      taxPercent: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}tax_percent'])!,
    );
  }

  @override
  $StoreCartLinesTable createAlias(String alias) {
    return $StoreCartLinesTable(attachedDatabase, alias);
  }
}

class StoreCartLine extends DataClass implements Insertable<StoreCartLine> {
  final int id;
  final String cartUuid;
  final int productId;
  final String productName;
  final String defaultCode;
  final String barcode;
  final double quantity;
  final double unitPrice;
  final double discount;
  final double taxPercent;
  const StoreCartLine(
      {required this.id,
      required this.cartUuid,
      required this.productId,
      required this.productName,
      required this.defaultCode,
      required this.barcode,
      required this.quantity,
      required this.unitPrice,
      required this.discount,
      required this.taxPercent});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cart_uuid'] = Variable<String>(cartUuid);
    map['product_id'] = Variable<int>(productId);
    map['product_name'] = Variable<String>(productName);
    map['default_code'] = Variable<String>(defaultCode);
    map['barcode'] = Variable<String>(barcode);
    map['quantity'] = Variable<double>(quantity);
    map['unit_price'] = Variable<double>(unitPrice);
    map['discount'] = Variable<double>(discount);
    map['tax_percent'] = Variable<double>(taxPercent);
    return map;
  }

  StoreCartLinesCompanion toCompanion(bool nullToAbsent) {
    return StoreCartLinesCompanion(
      id: Value(id),
      cartUuid: Value(cartUuid),
      productId: Value(productId),
      productName: Value(productName),
      defaultCode: Value(defaultCode),
      barcode: Value(barcode),
      quantity: Value(quantity),
      unitPrice: Value(unitPrice),
      discount: Value(discount),
      taxPercent: Value(taxPercent),
    );
  }

  factory StoreCartLine.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoreCartLine(
      id: serializer.fromJson<int>(json['id']),
      cartUuid: serializer.fromJson<String>(json['cartUuid']),
      productId: serializer.fromJson<int>(json['productId']),
      productName: serializer.fromJson<String>(json['productName']),
      defaultCode: serializer.fromJson<String>(json['defaultCode']),
      barcode: serializer.fromJson<String>(json['barcode']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unitPrice: serializer.fromJson<double>(json['unitPrice']),
      discount: serializer.fromJson<double>(json['discount']),
      taxPercent: serializer.fromJson<double>(json['taxPercent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cartUuid': serializer.toJson<String>(cartUuid),
      'productId': serializer.toJson<int>(productId),
      'productName': serializer.toJson<String>(productName),
      'defaultCode': serializer.toJson<String>(defaultCode),
      'barcode': serializer.toJson<String>(barcode),
      'quantity': serializer.toJson<double>(quantity),
      'unitPrice': serializer.toJson<double>(unitPrice),
      'discount': serializer.toJson<double>(discount),
      'taxPercent': serializer.toJson<double>(taxPercent),
    };
  }

  StoreCartLine copyWith(
          {int? id,
          String? cartUuid,
          int? productId,
          String? productName,
          String? defaultCode,
          String? barcode,
          double? quantity,
          double? unitPrice,
          double? discount,
          double? taxPercent}) =>
      StoreCartLine(
        id: id ?? this.id,
        cartUuid: cartUuid ?? this.cartUuid,
        productId: productId ?? this.productId,
        productName: productName ?? this.productName,
        defaultCode: defaultCode ?? this.defaultCode,
        barcode: barcode ?? this.barcode,
        quantity: quantity ?? this.quantity,
        unitPrice: unitPrice ?? this.unitPrice,
        discount: discount ?? this.discount,
        taxPercent: taxPercent ?? this.taxPercent,
      );
  StoreCartLine copyWithCompanion(StoreCartLinesCompanion data) {
    return StoreCartLine(
      id: data.id.present ? data.id.value : this.id,
      cartUuid: data.cartUuid.present ? data.cartUuid.value : this.cartUuid,
      productId: data.productId.present ? data.productId.value : this.productId,
      productName:
          data.productName.present ? data.productName.value : this.productName,
      defaultCode:
          data.defaultCode.present ? data.defaultCode.value : this.defaultCode,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unitPrice: data.unitPrice.present ? data.unitPrice.value : this.unitPrice,
      discount: data.discount.present ? data.discount.value : this.discount,
      taxPercent:
          data.taxPercent.present ? data.taxPercent.value : this.taxPercent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoreCartLine(')
          ..write('id: $id, ')
          ..write('cartUuid: $cartUuid, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('discount: $discount, ')
          ..write('taxPercent: $taxPercent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cartUuid, productId, productName,
      defaultCode, barcode, quantity, unitPrice, discount, taxPercent);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoreCartLine &&
          other.id == this.id &&
          other.cartUuid == this.cartUuid &&
          other.productId == this.productId &&
          other.productName == this.productName &&
          other.defaultCode == this.defaultCode &&
          other.barcode == this.barcode &&
          other.quantity == this.quantity &&
          other.unitPrice == this.unitPrice &&
          other.discount == this.discount &&
          other.taxPercent == this.taxPercent);
}

class StoreCartLinesCompanion extends UpdateCompanion<StoreCartLine> {
  final Value<int> id;
  final Value<String> cartUuid;
  final Value<int> productId;
  final Value<String> productName;
  final Value<String> defaultCode;
  final Value<String> barcode;
  final Value<double> quantity;
  final Value<double> unitPrice;
  final Value<double> discount;
  final Value<double> taxPercent;
  const StoreCartLinesCompanion({
    this.id = const Value.absent(),
    this.cartUuid = const Value.absent(),
    this.productId = const Value.absent(),
    this.productName = const Value.absent(),
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.discount = const Value.absent(),
    this.taxPercent = const Value.absent(),
  });
  StoreCartLinesCompanion.insert({
    this.id = const Value.absent(),
    required String cartUuid,
    required int productId,
    required String productName,
    this.defaultCode = const Value.absent(),
    this.barcode = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unitPrice = const Value.absent(),
    this.discount = const Value.absent(),
    this.taxPercent = const Value.absent(),
  })  : cartUuid = Value(cartUuid),
        productId = Value(productId),
        productName = Value(productName);
  static Insertable<StoreCartLine> custom({
    Expression<int>? id,
    Expression<String>? cartUuid,
    Expression<int>? productId,
    Expression<String>? productName,
    Expression<String>? defaultCode,
    Expression<String>? barcode,
    Expression<double>? quantity,
    Expression<double>? unitPrice,
    Expression<double>? discount,
    Expression<double>? taxPercent,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cartUuid != null) 'cart_uuid': cartUuid,
      if (productId != null) 'product_id': productId,
      if (productName != null) 'product_name': productName,
      if (defaultCode != null) 'default_code': defaultCode,
      if (barcode != null) 'barcode': barcode,
      if (quantity != null) 'quantity': quantity,
      if (unitPrice != null) 'unit_price': unitPrice,
      if (discount != null) 'discount': discount,
      if (taxPercent != null) 'tax_percent': taxPercent,
    });
  }

  StoreCartLinesCompanion copyWith(
      {Value<int>? id,
      Value<String>? cartUuid,
      Value<int>? productId,
      Value<String>? productName,
      Value<String>? defaultCode,
      Value<String>? barcode,
      Value<double>? quantity,
      Value<double>? unitPrice,
      Value<double>? discount,
      Value<double>? taxPercent}) {
    return StoreCartLinesCompanion(
      id: id ?? this.id,
      cartUuid: cartUuid ?? this.cartUuid,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      defaultCode: defaultCode ?? this.defaultCode,
      barcode: barcode ?? this.barcode,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      taxPercent: taxPercent ?? this.taxPercent,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cartUuid.present) {
      map['cart_uuid'] = Variable<String>(cartUuid.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<int>(productId.value);
    }
    if (productName.present) {
      map['product_name'] = Variable<String>(productName.value);
    }
    if (defaultCode.present) {
      map['default_code'] = Variable<String>(defaultCode.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unitPrice.present) {
      map['unit_price'] = Variable<double>(unitPrice.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (taxPercent.present) {
      map['tax_percent'] = Variable<double>(taxPercent.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoreCartLinesCompanion(')
          ..write('id: $id, ')
          ..write('cartUuid: $cartUuid, ')
          ..write('productId: $productId, ')
          ..write('productName: $productName, ')
          ..write('defaultCode: $defaultCode, ')
          ..write('barcode: $barcode, ')
          ..write('quantity: $quantity, ')
          ..write('unitPrice: $unitPrice, ')
          ..write('discount: $discount, ')
          ..write('taxPercent: $taxPercent')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $PricelistsTable pricelists = $PricelistsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $InvoicesTable invoices = $InvoicesTable(this);
  late final $VisitConceptsTable visitConcepts = $VisitConceptsTable(this);
  late final $PaymentMethodsTable paymentMethods = $PaymentMethodsTable(this);
  late final $RouteStopsTable routeStops = $RouteStopsTable(this);
  late final $OrderHistoryTable orderHistory = $OrderHistoryTable(this);
  late final $OutboxQueueTable outboxQueue = $OutboxQueueTable(this);
  late final $SyncMetadataTable syncMetadata = $SyncMetadataTable(this);
  late final $StoreCartsTable storeCarts = $StoreCartsTable(this);
  late final $StoreCartLinesTable storeCartLines = $StoreCartLinesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        products,
        pricelists,
        customers,
        invoices,
        visitConcepts,
        paymentMethods,
        routeStops,
        orderHistory,
        outboxQueue,
        syncMetadata,
        storeCarts,
        storeCartLines
      ];
}

typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  Value<int> id,
  Value<int?> productTmplId,
  required String name,
  Value<String> defaultCode,
  Value<String> barcode,
  Value<double> listPrice,
  Value<double> qtyAvailable,
  Value<String> uomName,
  Value<int?> categoryId,
  Value<String> categoryName,
  Value<String> taxesJson,
  Value<bool> hasImage,
  Value<String?> imageUrl,
  Value<bool> active,
  Value<String?> writeDate,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<int> id,
  Value<int?> productTmplId,
  Value<String> name,
  Value<String> defaultCode,
  Value<String> barcode,
  Value<double> listPrice,
  Value<double> qtyAvailable,
  Value<String> uomName,
  Value<int?> categoryId,
  Value<String> categoryName,
  Value<String> taxesJson,
  Value<bool> hasImage,
  Value<String?> imageUrl,
  Value<bool> active,
  Value<String?> writeDate,
});

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get productTmplId => $composableBuilder(
      column: $table.productTmplId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultCode => $composableBuilder(
      column: $table.defaultCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get listPrice => $composableBuilder(
      column: $table.listPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get qtyAvailable => $composableBuilder(
      column: $table.qtyAvailable, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get uomName => $composableBuilder(
      column: $table.uomName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categoryName => $composableBuilder(
      column: $table.categoryName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taxesJson => $composableBuilder(
      column: $table.taxesJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasImage => $composableBuilder(
      column: $table.hasImage, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get writeDate => $composableBuilder(
      column: $table.writeDate, builder: (column) => ColumnFilters(column));
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get productTmplId => $composableBuilder(
      column: $table.productTmplId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultCode => $composableBuilder(
      column: $table.defaultCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get listPrice => $composableBuilder(
      column: $table.listPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get qtyAvailable => $composableBuilder(
      column: $table.qtyAvailable,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get uomName => $composableBuilder(
      column: $table.uomName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categoryName => $composableBuilder(
      column: $table.categoryName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taxesJson => $composableBuilder(
      column: $table.taxesJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasImage => $composableBuilder(
      column: $table.hasImage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get imageUrl => $composableBuilder(
      column: $table.imageUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get writeDate => $composableBuilder(
      column: $table.writeDate, builder: (column) => ColumnOrderings(column));
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get productTmplId => $composableBuilder(
      column: $table.productTmplId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get defaultCode => $composableBuilder(
      column: $table.defaultCode, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get listPrice =>
      $composableBuilder(column: $table.listPrice, builder: (column) => column);

  GeneratedColumn<double> get qtyAvailable => $composableBuilder(
      column: $table.qtyAvailable, builder: (column) => column);

  GeneratedColumn<String> get uomName =>
      $composableBuilder(column: $table.uomName, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get categoryName => $composableBuilder(
      column: $table.categoryName, builder: (column) => column);

  GeneratedColumn<String> get taxesJson =>
      $composableBuilder(column: $table.taxesJson, builder: (column) => column);

  GeneratedColumn<bool> get hasImage =>
      $composableBuilder(column: $table.hasImage, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get writeDate =>
      $composableBuilder(column: $table.writeDate, builder: (column) => column);
}

class $$ProductsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ProductsTable,
    Product,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
    Product,
    PrefetchHooks Function()> {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> productTmplId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> defaultCode = const Value.absent(),
            Value<String> barcode = const Value.absent(),
            Value<double> listPrice = const Value.absent(),
            Value<double> qtyAvailable = const Value.absent(),
            Value<String> uomName = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            Value<String> categoryName = const Value.absent(),
            Value<String> taxesJson = const Value.absent(),
            Value<bool> hasImage = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<bool> active = const Value.absent(),
            Value<String?> writeDate = const Value.absent(),
          }) =>
              ProductsCompanion(
            id: id,
            productTmplId: productTmplId,
            name: name,
            defaultCode: defaultCode,
            barcode: barcode,
            listPrice: listPrice,
            qtyAvailable: qtyAvailable,
            uomName: uomName,
            categoryId: categoryId,
            categoryName: categoryName,
            taxesJson: taxesJson,
            hasImage: hasImage,
            imageUrl: imageUrl,
            active: active,
            writeDate: writeDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int?> productTmplId = const Value.absent(),
            required String name,
            Value<String> defaultCode = const Value.absent(),
            Value<String> barcode = const Value.absent(),
            Value<double> listPrice = const Value.absent(),
            Value<double> qtyAvailable = const Value.absent(),
            Value<String> uomName = const Value.absent(),
            Value<int?> categoryId = const Value.absent(),
            Value<String> categoryName = const Value.absent(),
            Value<String> taxesJson = const Value.absent(),
            Value<bool> hasImage = const Value.absent(),
            Value<String?> imageUrl = const Value.absent(),
            Value<bool> active = const Value.absent(),
            Value<String?> writeDate = const Value.absent(),
          }) =>
              ProductsCompanion.insert(
            id: id,
            productTmplId: productTmplId,
            name: name,
            defaultCode: defaultCode,
            barcode: barcode,
            listPrice: listPrice,
            qtyAvailable: qtyAvailable,
            uomName: uomName,
            categoryId: categoryId,
            categoryName: categoryName,
            taxesJson: taxesJson,
            hasImage: hasImage,
            imageUrl: imageUrl,
            active: active,
            writeDate: writeDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ProductsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ProductsTable,
    Product,
    $$ProductsTableFilterComposer,
    $$ProductsTableOrderingComposer,
    $$ProductsTableAnnotationComposer,
    $$ProductsTableCreateCompanionBuilder,
    $$ProductsTableUpdateCompanionBuilder,
    (Product, BaseReferences<_$AppDatabase, $ProductsTable, Product>),
    Product,
    PrefetchHooks Function()>;
typedef $$PricelistsTableCreateCompanionBuilder = PricelistsCompanion Function({
  Value<int> id,
  required String name,
  Value<String> currencyName,
  Value<String> itemsJson,
});
typedef $$PricelistsTableUpdateCompanionBuilder = PricelistsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> currencyName,
  Value<String> itemsJson,
});

class $$PricelistsTableFilterComposer
    extends Composer<_$AppDatabase, $PricelistsTable> {
  $$PricelistsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currencyName => $composableBuilder(
      column: $table.currencyName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnFilters(column));
}

class $$PricelistsTableOrderingComposer
    extends Composer<_$AppDatabase, $PricelistsTable> {
  $$PricelistsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currencyName => $composableBuilder(
      column: $table.currencyName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemsJson => $composableBuilder(
      column: $table.itemsJson, builder: (column) => ColumnOrderings(column));
}

class $$PricelistsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PricelistsTable> {
  $$PricelistsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get currencyName => $composableBuilder(
      column: $table.currencyName, builder: (column) => column);

  GeneratedColumn<String> get itemsJson =>
      $composableBuilder(column: $table.itemsJson, builder: (column) => column);
}

class $$PricelistsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PricelistsTable,
    Pricelist,
    $$PricelistsTableFilterComposer,
    $$PricelistsTableOrderingComposer,
    $$PricelistsTableAnnotationComposer,
    $$PricelistsTableCreateCompanionBuilder,
    $$PricelistsTableUpdateCompanionBuilder,
    (Pricelist, BaseReferences<_$AppDatabase, $PricelistsTable, Pricelist>),
    Pricelist,
    PrefetchHooks Function()> {
  $$PricelistsTableTableManager(_$AppDatabase db, $PricelistsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PricelistsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PricelistsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PricelistsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> currencyName = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
          }) =>
              PricelistsCompanion(
            id: id,
            name: name,
            currencyName: currencyName,
            itemsJson: itemsJson,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> currencyName = const Value.absent(),
            Value<String> itemsJson = const Value.absent(),
          }) =>
              PricelistsCompanion.insert(
            id: id,
            name: name,
            currencyName: currencyName,
            itemsJson: itemsJson,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PricelistsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PricelistsTable,
    Pricelist,
    $$PricelistsTableFilterComposer,
    $$PricelistsTableOrderingComposer,
    $$PricelistsTableAnnotationComposer,
    $$PricelistsTableCreateCompanionBuilder,
    $$PricelistsTableUpdateCompanionBuilder,
    (Pricelist, BaseReferences<_$AppDatabase, $PricelistsTable, Pricelist>),
    Pricelist,
    PrefetchHooks Function()>;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  Value<int> id,
  required String name,
  Value<String> vat,
  Value<String> phone,
  Value<String> mobile,
  Value<String> email,
  Value<String> street,
  Value<String> city,
  Value<int?> pricelistId,
  Value<String> paymentTermName,
  Value<double> creditLimit,
  Value<double> totalDue,
  Value<double> overdueAmount,
  Value<double> latitude,
  Value<double> longitude,
  Value<bool> active,
  Value<String?> writeDate,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> vat,
  Value<String> phone,
  Value<String> mobile,
  Value<String> email,
  Value<String> street,
  Value<String> city,
  Value<int?> pricelistId,
  Value<String> paymentTermName,
  Value<double> creditLimit,
  Value<double> totalDue,
  Value<double> overdueAmount,
  Value<double> latitude,
  Value<double> longitude,
  Value<bool> active,
  Value<String?> writeDate,
});

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get vat => $composableBuilder(
      column: $table.vat, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mobile => $composableBuilder(
      column: $table.mobile, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get street => $composableBuilder(
      column: $table.street, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pricelistId => $composableBuilder(
      column: $table.pricelistId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get paymentTermName => $composableBuilder(
      column: $table.paymentTermName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalDue => $composableBuilder(
      column: $table.totalDue, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get overdueAmount => $composableBuilder(
      column: $table.overdueAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get writeDate => $composableBuilder(
      column: $table.writeDate, builder: (column) => ColumnFilters(column));
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get vat => $composableBuilder(
      column: $table.vat, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mobile => $composableBuilder(
      column: $table.mobile, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get street => $composableBuilder(
      column: $table.street, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pricelistId => $composableBuilder(
      column: $table.pricelistId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get paymentTermName => $composableBuilder(
      column: $table.paymentTermName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalDue => $composableBuilder(
      column: $table.totalDue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get overdueAmount => $composableBuilder(
      column: $table.overdueAmount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get latitude => $composableBuilder(
      column: $table.latitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get longitude => $composableBuilder(
      column: $table.longitude, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get writeDate => $composableBuilder(
      column: $table.writeDate, builder: (column) => ColumnOrderings(column));
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get vat =>
      $composableBuilder(column: $table.vat, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get mobile =>
      $composableBuilder(column: $table.mobile, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get street =>
      $composableBuilder(column: $table.street, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<int> get pricelistId => $composableBuilder(
      column: $table.pricelistId, builder: (column) => column);

  GeneratedColumn<String> get paymentTermName => $composableBuilder(
      column: $table.paymentTermName, builder: (column) => column);

  GeneratedColumn<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<double> get totalDue =>
      $composableBuilder(column: $table.totalDue, builder: (column) => column);

  GeneratedColumn<double> get overdueAmount => $composableBuilder(
      column: $table.overdueAmount, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<String> get writeDate =>
      $composableBuilder(column: $table.writeDate, builder: (column) => column);
}

class $$CustomersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomersTable,
    Customer,
    $$CustomersTableFilterComposer,
    $$CustomersTableOrderingComposer,
    $$CustomersTableAnnotationComposer,
    $$CustomersTableCreateCompanionBuilder,
    $$CustomersTableUpdateCompanionBuilder,
    (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
    Customer,
    PrefetchHooks Function()> {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> vat = const Value.absent(),
            Value<String> phone = const Value.absent(),
            Value<String> mobile = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> street = const Value.absent(),
            Value<String> city = const Value.absent(),
            Value<int?> pricelistId = const Value.absent(),
            Value<String> paymentTermName = const Value.absent(),
            Value<double> creditLimit = const Value.absent(),
            Value<double> totalDue = const Value.absent(),
            Value<double> overdueAmount = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<bool> active = const Value.absent(),
            Value<String?> writeDate = const Value.absent(),
          }) =>
              CustomersCompanion(
            id: id,
            name: name,
            vat: vat,
            phone: phone,
            mobile: mobile,
            email: email,
            street: street,
            city: city,
            pricelistId: pricelistId,
            paymentTermName: paymentTermName,
            creditLimit: creditLimit,
            totalDue: totalDue,
            overdueAmount: overdueAmount,
            latitude: latitude,
            longitude: longitude,
            active: active,
            writeDate: writeDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> vat = const Value.absent(),
            Value<String> phone = const Value.absent(),
            Value<String> mobile = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> street = const Value.absent(),
            Value<String> city = const Value.absent(),
            Value<int?> pricelistId = const Value.absent(),
            Value<String> paymentTermName = const Value.absent(),
            Value<double> creditLimit = const Value.absent(),
            Value<double> totalDue = const Value.absent(),
            Value<double> overdueAmount = const Value.absent(),
            Value<double> latitude = const Value.absent(),
            Value<double> longitude = const Value.absent(),
            Value<bool> active = const Value.absent(),
            Value<String?> writeDate = const Value.absent(),
          }) =>
              CustomersCompanion.insert(
            id: id,
            name: name,
            vat: vat,
            phone: phone,
            mobile: mobile,
            email: email,
            street: street,
            city: city,
            pricelistId: pricelistId,
            paymentTermName: paymentTermName,
            creditLimit: creditLimit,
            totalDue: totalDue,
            overdueAmount: overdueAmount,
            latitude: latitude,
            longitude: longitude,
            active: active,
            writeDate: writeDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomersTable,
    Customer,
    $$CustomersTableFilterComposer,
    $$CustomersTableOrderingComposer,
    $$CustomersTableAnnotationComposer,
    $$CustomersTableCreateCompanionBuilder,
    $$CustomersTableUpdateCompanionBuilder,
    (Customer, BaseReferences<_$AppDatabase, $CustomersTable, Customer>),
    Customer,
    PrefetchHooks Function()>;
typedef $$InvoicesTableCreateCompanionBuilder = InvoicesCompanion Function({
  Value<int> id,
  required String name,
  required int partnerId,
  Value<String?> invoiceDate,
  Value<String?> invoiceDateDue,
  Value<double> amountTotal,
  Value<double> amountResidual,
  Value<int> daysOverdue,
  Value<String> state,
  Value<String?> writeDate,
});
typedef $$InvoicesTableUpdateCompanionBuilder = InvoicesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> partnerId,
  Value<String?> invoiceDate,
  Value<String?> invoiceDateDue,
  Value<double> amountTotal,
  Value<double> amountResidual,
  Value<int> daysOverdue,
  Value<String> state,
  Value<String?> writeDate,
});

class $$InvoicesTableFilterComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceDate => $composableBuilder(
      column: $table.invoiceDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get invoiceDateDue => $composableBuilder(
      column: $table.invoiceDateDue,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amountTotal => $composableBuilder(
      column: $table.amountTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amountResidual => $composableBuilder(
      column: $table.amountResidual,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get daysOverdue => $composableBuilder(
      column: $table.daysOverdue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get writeDate => $composableBuilder(
      column: $table.writeDate, builder: (column) => ColumnFilters(column));
}

class $$InvoicesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceDate => $composableBuilder(
      column: $table.invoiceDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get invoiceDateDue => $composableBuilder(
      column: $table.invoiceDateDue,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amountTotal => $composableBuilder(
      column: $table.amountTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amountResidual => $composableBuilder(
      column: $table.amountResidual,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get daysOverdue => $composableBuilder(
      column: $table.daysOverdue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get writeDate => $composableBuilder(
      column: $table.writeDate, builder: (column) => ColumnOrderings(column));
}

class $$InvoicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoicesTable> {
  $$InvoicesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get invoiceDate => $composableBuilder(
      column: $table.invoiceDate, builder: (column) => column);

  GeneratedColumn<String> get invoiceDateDue => $composableBuilder(
      column: $table.invoiceDateDue, builder: (column) => column);

  GeneratedColumn<double> get amountTotal => $composableBuilder(
      column: $table.amountTotal, builder: (column) => column);

  GeneratedColumn<double> get amountResidual => $composableBuilder(
      column: $table.amountResidual, builder: (column) => column);

  GeneratedColumn<int> get daysOverdue => $composableBuilder(
      column: $table.daysOverdue, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get writeDate =>
      $composableBuilder(column: $table.writeDate, builder: (column) => column);
}

class $$InvoicesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $InvoicesTable,
    Invoice,
    $$InvoicesTableFilterComposer,
    $$InvoicesTableOrderingComposer,
    $$InvoicesTableAnnotationComposer,
    $$InvoicesTableCreateCompanionBuilder,
    $$InvoicesTableUpdateCompanionBuilder,
    (Invoice, BaseReferences<_$AppDatabase, $InvoicesTable, Invoice>),
    Invoice,
    PrefetchHooks Function()> {
  $$InvoicesTableTableManager(_$AppDatabase db, $InvoicesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<int> partnerId = const Value.absent(),
            Value<String?> invoiceDate = const Value.absent(),
            Value<String?> invoiceDateDue = const Value.absent(),
            Value<double> amountTotal = const Value.absent(),
            Value<double> amountResidual = const Value.absent(),
            Value<int> daysOverdue = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<String?> writeDate = const Value.absent(),
          }) =>
              InvoicesCompanion(
            id: id,
            name: name,
            partnerId: partnerId,
            invoiceDate: invoiceDate,
            invoiceDateDue: invoiceDateDue,
            amountTotal: amountTotal,
            amountResidual: amountResidual,
            daysOverdue: daysOverdue,
            state: state,
            writeDate: writeDate,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required int partnerId,
            Value<String?> invoiceDate = const Value.absent(),
            Value<String?> invoiceDateDue = const Value.absent(),
            Value<double> amountTotal = const Value.absent(),
            Value<double> amountResidual = const Value.absent(),
            Value<int> daysOverdue = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<String?> writeDate = const Value.absent(),
          }) =>
              InvoicesCompanion.insert(
            id: id,
            name: name,
            partnerId: partnerId,
            invoiceDate: invoiceDate,
            invoiceDateDue: invoiceDateDue,
            amountTotal: amountTotal,
            amountResidual: amountResidual,
            daysOverdue: daysOverdue,
            state: state,
            writeDate: writeDate,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$InvoicesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $InvoicesTable,
    Invoice,
    $$InvoicesTableFilterComposer,
    $$InvoicesTableOrderingComposer,
    $$InvoicesTableAnnotationComposer,
    $$InvoicesTableCreateCompanionBuilder,
    $$InvoicesTableUpdateCompanionBuilder,
    (Invoice, BaseReferences<_$AppDatabase, $InvoicesTable, Invoice>),
    Invoice,
    PrefetchHooks Function()>;
typedef $$VisitConceptsTableCreateCompanionBuilder = VisitConceptsCompanion
    Function({
  Value<int> id,
  required String name,
  Value<String> actionType,
  Value<bool> requiresPhoto,
  Value<bool> requiresNotes,
  Value<int> sequence,
  Value<bool> active,
});
typedef $$VisitConceptsTableUpdateCompanionBuilder = VisitConceptsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> actionType,
  Value<bool> requiresPhoto,
  Value<bool> requiresNotes,
  Value<int> sequence,
  Value<bool> active,
});

class $$VisitConceptsTableFilterComposer
    extends Composer<_$AppDatabase, $VisitConceptsTable> {
  $$VisitConceptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get requiresPhoto => $composableBuilder(
      column: $table.requiresPhoto, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get requiresNotes => $composableBuilder(
      column: $table.requiresNotes, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sequence => $composableBuilder(
      column: $table.sequence, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnFilters(column));
}

class $$VisitConceptsTableOrderingComposer
    extends Composer<_$AppDatabase, $VisitConceptsTable> {
  $$VisitConceptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get requiresPhoto => $composableBuilder(
      column: $table.requiresPhoto,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get requiresNotes => $composableBuilder(
      column: $table.requiresNotes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sequence => $composableBuilder(
      column: $table.sequence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get active => $composableBuilder(
      column: $table.active, builder: (column) => ColumnOrderings(column));
}

class $$VisitConceptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisitConceptsTable> {
  $$VisitConceptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get actionType => $composableBuilder(
      column: $table.actionType, builder: (column) => column);

  GeneratedColumn<bool> get requiresPhoto => $composableBuilder(
      column: $table.requiresPhoto, builder: (column) => column);

  GeneratedColumn<bool> get requiresNotes => $composableBuilder(
      column: $table.requiresNotes, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);
}

class $$VisitConceptsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $VisitConceptsTable,
    VisitConcept,
    $$VisitConceptsTableFilterComposer,
    $$VisitConceptsTableOrderingComposer,
    $$VisitConceptsTableAnnotationComposer,
    $$VisitConceptsTableCreateCompanionBuilder,
    $$VisitConceptsTableUpdateCompanionBuilder,
    (
      VisitConcept,
      BaseReferences<_$AppDatabase, $VisitConceptsTable, VisitConcept>
    ),
    VisitConcept,
    PrefetchHooks Function()> {
  $$VisitConceptsTableTableManager(_$AppDatabase db, $VisitConceptsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisitConceptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisitConceptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VisitConceptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> actionType = const Value.absent(),
            Value<bool> requiresPhoto = const Value.absent(),
            Value<bool> requiresNotes = const Value.absent(),
            Value<int> sequence = const Value.absent(),
            Value<bool> active = const Value.absent(),
          }) =>
              VisitConceptsCompanion(
            id: id,
            name: name,
            actionType: actionType,
            requiresPhoto: requiresPhoto,
            requiresNotes: requiresNotes,
            sequence: sequence,
            active: active,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> actionType = const Value.absent(),
            Value<bool> requiresPhoto = const Value.absent(),
            Value<bool> requiresNotes = const Value.absent(),
            Value<int> sequence = const Value.absent(),
            Value<bool> active = const Value.absent(),
          }) =>
              VisitConceptsCompanion.insert(
            id: id,
            name: name,
            actionType: actionType,
            requiresPhoto: requiresPhoto,
            requiresNotes: requiresNotes,
            sequence: sequence,
            active: active,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VisitConceptsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $VisitConceptsTable,
    VisitConcept,
    $$VisitConceptsTableFilterComposer,
    $$VisitConceptsTableOrderingComposer,
    $$VisitConceptsTableAnnotationComposer,
    $$VisitConceptsTableCreateCompanionBuilder,
    $$VisitConceptsTableUpdateCompanionBuilder,
    (
      VisitConcept,
      BaseReferences<_$AppDatabase, $VisitConceptsTable, VisitConcept>
    ),
    VisitConcept,
    PrefetchHooks Function()>;
typedef $$PaymentMethodsTableCreateCompanionBuilder = PaymentMethodsCompanion
    Function({
  Value<int> id,
  required String name,
  Value<String> type,
});
typedef $$PaymentMethodsTableUpdateCompanionBuilder = PaymentMethodsCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> type,
});

class $$PaymentMethodsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentMethodsTable> {
  $$PaymentMethodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));
}

class $$PaymentMethodsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentMethodsTable> {
  $$PaymentMethodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));
}

class $$PaymentMethodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentMethodsTable> {
  $$PaymentMethodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);
}

class $$PaymentMethodsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PaymentMethodsTable,
    PaymentMethod,
    $$PaymentMethodsTableFilterComposer,
    $$PaymentMethodsTableOrderingComposer,
    $$PaymentMethodsTableAnnotationComposer,
    $$PaymentMethodsTableCreateCompanionBuilder,
    $$PaymentMethodsTableUpdateCompanionBuilder,
    (
      PaymentMethod,
      BaseReferences<_$AppDatabase, $PaymentMethodsTable, PaymentMethod>
    ),
    PaymentMethod,
    PrefetchHooks Function()> {
  $$PaymentMethodsTableTableManager(
      _$AppDatabase db, $PaymentMethodsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentMethodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentMethodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentMethodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
          }) =>
              PaymentMethodsCompanion(
            id: id,
            name: name,
            type: type,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            Value<String> type = const Value.absent(),
          }) =>
              PaymentMethodsCompanion.insert(
            id: id,
            name: name,
            type: type,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PaymentMethodsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PaymentMethodsTable,
    PaymentMethod,
    $$PaymentMethodsTableFilterComposer,
    $$PaymentMethodsTableOrderingComposer,
    $$PaymentMethodsTableAnnotationComposer,
    $$PaymentMethodsTableCreateCompanionBuilder,
    $$PaymentMethodsTableUpdateCompanionBuilder,
    (
      PaymentMethod,
      BaseReferences<_$AppDatabase, $PaymentMethodsTable, PaymentMethod>
    ),
    PaymentMethod,
    PrefetchHooks Function()>;
typedef $$RouteStopsTableCreateCompanionBuilder = RouteStopsCompanion Function({
  Value<int> id,
  required int routeId,
  required String routeName,
  required int dayOfWeek,
  Value<int> sequence,
  required int partnerId,
  Value<String> notes,
});
typedef $$RouteStopsTableUpdateCompanionBuilder = RouteStopsCompanion Function({
  Value<int> id,
  Value<int> routeId,
  Value<String> routeName,
  Value<int> dayOfWeek,
  Value<int> sequence,
  Value<int> partnerId,
  Value<String> notes,
});

class $$RouteStopsTableFilterComposer
    extends Composer<_$AppDatabase, $RouteStopsTable> {
  $$RouteStopsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get routeId => $composableBuilder(
      column: $table.routeId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get routeName => $composableBuilder(
      column: $table.routeName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dayOfWeek => $composableBuilder(
      column: $table.dayOfWeek, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sequence => $composableBuilder(
      column: $table.sequence, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$RouteStopsTableOrderingComposer
    extends Composer<_$AppDatabase, $RouteStopsTable> {
  $$RouteStopsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get routeId => $composableBuilder(
      column: $table.routeId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get routeName => $composableBuilder(
      column: $table.routeName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dayOfWeek => $composableBuilder(
      column: $table.dayOfWeek, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sequence => $composableBuilder(
      column: $table.sequence, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$RouteStopsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RouteStopsTable> {
  $$RouteStopsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get routeId =>
      $composableBuilder(column: $table.routeId, builder: (column) => column);

  GeneratedColumn<String> get routeName =>
      $composableBuilder(column: $table.routeName, builder: (column) => column);

  GeneratedColumn<int> get dayOfWeek =>
      $composableBuilder(column: $table.dayOfWeek, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$RouteStopsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RouteStopsTable,
    RouteStop,
    $$RouteStopsTableFilterComposer,
    $$RouteStopsTableOrderingComposer,
    $$RouteStopsTableAnnotationComposer,
    $$RouteStopsTableCreateCompanionBuilder,
    $$RouteStopsTableUpdateCompanionBuilder,
    (RouteStop, BaseReferences<_$AppDatabase, $RouteStopsTable, RouteStop>),
    RouteStop,
    PrefetchHooks Function()> {
  $$RouteStopsTableTableManager(_$AppDatabase db, $RouteStopsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RouteStopsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RouteStopsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RouteStopsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> routeId = const Value.absent(),
            Value<String> routeName = const Value.absent(),
            Value<int> dayOfWeek = const Value.absent(),
            Value<int> sequence = const Value.absent(),
            Value<int> partnerId = const Value.absent(),
            Value<String> notes = const Value.absent(),
          }) =>
              RouteStopsCompanion(
            id: id,
            routeId: routeId,
            routeName: routeName,
            dayOfWeek: dayOfWeek,
            sequence: sequence,
            partnerId: partnerId,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int routeId,
            required String routeName,
            required int dayOfWeek,
            Value<int> sequence = const Value.absent(),
            required int partnerId,
            Value<String> notes = const Value.absent(),
          }) =>
              RouteStopsCompanion.insert(
            id: id,
            routeId: routeId,
            routeName: routeName,
            dayOfWeek: dayOfWeek,
            sequence: sequence,
            partnerId: partnerId,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$RouteStopsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RouteStopsTable,
    RouteStop,
    $$RouteStopsTableFilterComposer,
    $$RouteStopsTableOrderingComposer,
    $$RouteStopsTableAnnotationComposer,
    $$RouteStopsTableCreateCompanionBuilder,
    $$RouteStopsTableUpdateCompanionBuilder,
    (RouteStop, BaseReferences<_$AppDatabase, $RouteStopsTable, RouteStop>),
    RouteStop,
    PrefetchHooks Function()>;
typedef $$OrderHistoryTableCreateCompanionBuilder = OrderHistoryCompanion
    Function({
  Value<int> id,
  required int partnerId,
  required String name,
  Value<String?> dateOrder,
  Value<String> state,
  Value<String> stateLabel,
  Value<double> amountTotal,
  Value<String> linesJson,
});
typedef $$OrderHistoryTableUpdateCompanionBuilder = OrderHistoryCompanion
    Function({
  Value<int> id,
  Value<int> partnerId,
  Value<String> name,
  Value<String?> dateOrder,
  Value<String> state,
  Value<String> stateLabel,
  Value<double> amountTotal,
  Value<String> linesJson,
});

class $$OrderHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $OrderHistoryTable> {
  $$OrderHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateOrder => $composableBuilder(
      column: $table.dateOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateLabel => $composableBuilder(
      column: $table.stateLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amountTotal => $composableBuilder(
      column: $table.amountTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linesJson => $composableBuilder(
      column: $table.linesJson, builder: (column) => ColumnFilters(column));
}

class $$OrderHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $OrderHistoryTable> {
  $$OrderHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateOrder => $composableBuilder(
      column: $table.dateOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateLabel => $composableBuilder(
      column: $table.stateLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amountTotal => $composableBuilder(
      column: $table.amountTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linesJson => $composableBuilder(
      column: $table.linesJson, builder: (column) => ColumnOrderings(column));
}

class $$OrderHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrderHistoryTable> {
  $$OrderHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dateOrder =>
      $composableBuilder(column: $table.dateOrder, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get stateLabel => $composableBuilder(
      column: $table.stateLabel, builder: (column) => column);

  GeneratedColumn<double> get amountTotal => $composableBuilder(
      column: $table.amountTotal, builder: (column) => column);

  GeneratedColumn<String> get linesJson =>
      $composableBuilder(column: $table.linesJson, builder: (column) => column);
}

class $$OrderHistoryTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OrderHistoryTable,
    OrderHistoryData,
    $$OrderHistoryTableFilterComposer,
    $$OrderHistoryTableOrderingComposer,
    $$OrderHistoryTableAnnotationComposer,
    $$OrderHistoryTableCreateCompanionBuilder,
    $$OrderHistoryTableUpdateCompanionBuilder,
    (
      OrderHistoryData,
      BaseReferences<_$AppDatabase, $OrderHistoryTable, OrderHistoryData>
    ),
    OrderHistoryData,
    PrefetchHooks Function()> {
  $$OrderHistoryTableTableManager(_$AppDatabase db, $OrderHistoryTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrderHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrderHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrderHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> partnerId = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> dateOrder = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<String> stateLabel = const Value.absent(),
            Value<double> amountTotal = const Value.absent(),
            Value<String> linesJson = const Value.absent(),
          }) =>
              OrderHistoryCompanion(
            id: id,
            partnerId: partnerId,
            name: name,
            dateOrder: dateOrder,
            state: state,
            stateLabel: stateLabel,
            amountTotal: amountTotal,
            linesJson: linesJson,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int partnerId,
            required String name,
            Value<String?> dateOrder = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<String> stateLabel = const Value.absent(),
            Value<double> amountTotal = const Value.absent(),
            Value<String> linesJson = const Value.absent(),
          }) =>
              OrderHistoryCompanion.insert(
            id: id,
            partnerId: partnerId,
            name: name,
            dateOrder: dateOrder,
            state: state,
            stateLabel: stateLabel,
            amountTotal: amountTotal,
            linesJson: linesJson,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OrderHistoryTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OrderHistoryTable,
    OrderHistoryData,
    $$OrderHistoryTableFilterComposer,
    $$OrderHistoryTableOrderingComposer,
    $$OrderHistoryTableAnnotationComposer,
    $$OrderHistoryTableCreateCompanionBuilder,
    $$OrderHistoryTableUpdateCompanionBuilder,
    (
      OrderHistoryData,
      BaseReferences<_$AppDatabase, $OrderHistoryTable, OrderHistoryData>
    ),
    OrderHistoryData,
    PrefetchHooks Function()>;
typedef $$OutboxQueueTableCreateCompanionBuilder = OutboxQueueCompanion
    Function({
  Value<int> id,
  required String clientUuid,
  required String entityType,
  Value<String> summaryTitle,
  Value<String?> dependsOnUuid,
  required String payloadJson,
  Value<String> status,
  Value<int?> remoteId,
  Value<String?> lastError,
  Value<int> attempts,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});
typedef $$OutboxQueueTableUpdateCompanionBuilder = OutboxQueueCompanion
    Function({
  Value<int> id,
  Value<String> clientUuid,
  Value<String> entityType,
  Value<String> summaryTitle,
  Value<String?> dependsOnUuid,
  Value<String> payloadJson,
  Value<String> status,
  Value<int?> remoteId,
  Value<String?> lastError,
  Value<int> attempts,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
});

class $$OutboxQueueTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxQueueTable> {
  $$OutboxQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get clientUuid => $composableBuilder(
      column: $table.clientUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get summaryTitle => $composableBuilder(
      column: $table.summaryTitle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dependsOnUuid => $composableBuilder(
      column: $table.dependsOnUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$OutboxQueueTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxQueueTable> {
  $$OutboxQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get clientUuid => $composableBuilder(
      column: $table.clientUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get summaryTitle => $composableBuilder(
      column: $table.summaryTitle,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dependsOnUuid => $composableBuilder(
      column: $table.dependsOnUuid,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get remoteId => $composableBuilder(
      column: $table.remoteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$OutboxQueueTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxQueueTable> {
  $$OutboxQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientUuid => $composableBuilder(
      column: $table.clientUuid, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get summaryTitle => $composableBuilder(
      column: $table.summaryTitle, builder: (column) => column);

  GeneratedColumn<String> get dependsOnUuid => $composableBuilder(
      column: $table.dependsOnUuid, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OutboxQueueTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutboxQueueTable,
    OutboxQueueData,
    $$OutboxQueueTableFilterComposer,
    $$OutboxQueueTableOrderingComposer,
    $$OutboxQueueTableAnnotationComposer,
    $$OutboxQueueTableCreateCompanionBuilder,
    $$OutboxQueueTableUpdateCompanionBuilder,
    (
      OutboxQueueData,
      BaseReferences<_$AppDatabase, $OutboxQueueTable, OutboxQueueData>
    ),
    OutboxQueueData,
    PrefetchHooks Function()> {
  $$OutboxQueueTableTableManager(_$AppDatabase db, $OutboxQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxQueueTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> clientUuid = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> summaryTitle = const Value.absent(),
            Value<String?> dependsOnUuid = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> remoteId = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              OutboxQueueCompanion(
            id: id,
            clientUuid: clientUuid,
            entityType: entityType,
            summaryTitle: summaryTitle,
            dependsOnUuid: dependsOnUuid,
            payloadJson: payloadJson,
            status: status,
            remoteId: remoteId,
            lastError: lastError,
            attempts: attempts,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String clientUuid,
            required String entityType,
            Value<String> summaryTitle = const Value.absent(),
            Value<String?> dependsOnUuid = const Value.absent(),
            required String payloadJson,
            Value<String> status = const Value.absent(),
            Value<int?> remoteId = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
          }) =>
              OutboxQueueCompanion.insert(
            id: id,
            clientUuid: clientUuid,
            entityType: entityType,
            summaryTitle: summaryTitle,
            dependsOnUuid: dependsOnUuid,
            payloadJson: payloadJson,
            status: status,
            remoteId: remoteId,
            lastError: lastError,
            attempts: attempts,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutboxQueueTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutboxQueueTable,
    OutboxQueueData,
    $$OutboxQueueTableFilterComposer,
    $$OutboxQueueTableOrderingComposer,
    $$OutboxQueueTableAnnotationComposer,
    $$OutboxQueueTableCreateCompanionBuilder,
    $$OutboxQueueTableUpdateCompanionBuilder,
    (
      OutboxQueueData,
      BaseReferences<_$AppDatabase, $OutboxQueueTable, OutboxQueueData>
    ),
    OutboxQueueData,
    PrefetchHooks Function()>;
typedef $$SyncMetadataTableCreateCompanionBuilder = SyncMetadataCompanion
    Function({
  required String entityKey,
  Value<String?> lastSyncedAt,
  Value<int> lastCount,
  Value<int> rowid,
});
typedef $$SyncMetadataTableUpdateCompanionBuilder = SyncMetadataCompanion
    Function({
  Value<String> entityKey,
  Value<String?> lastSyncedAt,
  Value<int> lastCount,
  Value<int> rowid,
});

class $$SyncMetadataTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get entityKey => $composableBuilder(
      column: $table.entityKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastCount => $composableBuilder(
      column: $table.lastCount, builder: (column) => ColumnFilters(column));
}

class $$SyncMetadataTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get entityKey => $composableBuilder(
      column: $table.entityKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastCount => $composableBuilder(
      column: $table.lastCount, builder: (column) => ColumnOrderings(column));
}

class $$SyncMetadataTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMetadataTable> {
  $$SyncMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get entityKey =>
      $composableBuilder(column: $table.entityKey, builder: (column) => column);

  GeneratedColumn<String> get lastSyncedAt => $composableBuilder(
      column: $table.lastSyncedAt, builder: (column) => column);

  GeneratedColumn<int> get lastCount =>
      $composableBuilder(column: $table.lastCount, builder: (column) => column);
}

class $$SyncMetadataTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMetadataTable,
    SyncMetadataData,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataData,
      BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>
    ),
    SyncMetadataData,
    PrefetchHooks Function()> {
  $$SyncMetadataTableTableManager(_$AppDatabase db, $SyncMetadataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> entityKey = const Value.absent(),
            Value<String?> lastSyncedAt = const Value.absent(),
            Value<int> lastCount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion(
            entityKey: entityKey,
            lastSyncedAt: lastSyncedAt,
            lastCount: lastCount,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String entityKey,
            Value<String?> lastSyncedAt = const Value.absent(),
            Value<int> lastCount = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMetadataCompanion.insert(
            entityKey: entityKey,
            lastSyncedAt: lastSyncedAt,
            lastCount: lastCount,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMetadataTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMetadataTable,
    SyncMetadataData,
    $$SyncMetadataTableFilterComposer,
    $$SyncMetadataTableOrderingComposer,
    $$SyncMetadataTableAnnotationComposer,
    $$SyncMetadataTableCreateCompanionBuilder,
    $$SyncMetadataTableUpdateCompanionBuilder,
    (
      SyncMetadataData,
      BaseReferences<_$AppDatabase, $SyncMetadataTable, SyncMetadataData>
    ),
    SyncMetadataData,
    PrefetchHooks Function()>;
typedef $$StoreCartsTableCreateCompanionBuilder = StoreCartsCompanion Function({
  required String localUuid,
  required String label,
  Value<int?> partnerId,
  Value<String> partnerName,
  Value<DateTime> startedAt,
  Value<String> status,
  Value<String?> odooOrderName,
  Value<int?> odooOrderId,
  Value<double> totalAmount,
  Value<String> note,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$StoreCartsTableUpdateCompanionBuilder = StoreCartsCompanion Function({
  Value<String> localUuid,
  Value<String> label,
  Value<int?> partnerId,
  Value<String> partnerName,
  Value<DateTime> startedAt,
  Value<String> status,
  Value<String?> odooOrderName,
  Value<int?> odooOrderId,
  Value<double> totalAmount,
  Value<String> note,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$StoreCartsTableFilterComposer
    extends Composer<_$AppDatabase, $StoreCartsTable> {
  $$StoreCartsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get localUuid => $composableBuilder(
      column: $table.localUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get partnerName => $composableBuilder(
      column: $table.partnerName, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get odooOrderName => $composableBuilder(
      column: $table.odooOrderName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get odooOrderId => $composableBuilder(
      column: $table.odooOrderId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$StoreCartsTableOrderingComposer
    extends Composer<_$AppDatabase, $StoreCartsTable> {
  $$StoreCartsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get localUuid => $composableBuilder(
      column: $table.localUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get partnerId => $composableBuilder(
      column: $table.partnerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get partnerName => $composableBuilder(
      column: $table.partnerName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get odooOrderName => $composableBuilder(
      column: $table.odooOrderName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get odooOrderId => $composableBuilder(
      column: $table.odooOrderId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$StoreCartsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoreCartsTable> {
  $$StoreCartsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get localUuid =>
      $composableBuilder(column: $table.localUuid, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get partnerId =>
      $composableBuilder(column: $table.partnerId, builder: (column) => column);

  GeneratedColumn<String> get partnerName => $composableBuilder(
      column: $table.partnerName, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get odooOrderName => $composableBuilder(
      column: $table.odooOrderName, builder: (column) => column);

  GeneratedColumn<int> get odooOrderId => $composableBuilder(
      column: $table.odooOrderId, builder: (column) => column);

  GeneratedColumn<double> get totalAmount => $composableBuilder(
      column: $table.totalAmount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$StoreCartsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoreCartsTable,
    StoreCart,
    $$StoreCartsTableFilterComposer,
    $$StoreCartsTableOrderingComposer,
    $$StoreCartsTableAnnotationComposer,
    $$StoreCartsTableCreateCompanionBuilder,
    $$StoreCartsTableUpdateCompanionBuilder,
    (StoreCart, BaseReferences<_$AppDatabase, $StoreCartsTable, StoreCart>),
    StoreCart,
    PrefetchHooks Function()> {
  $$StoreCartsTableTableManager(_$AppDatabase db, $StoreCartsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreCartsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreCartsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreCartsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> localUuid = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<int?> partnerId = const Value.absent(),
            Value<String> partnerName = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> odooOrderName = const Value.absent(),
            Value<int?> odooOrderId = const Value.absent(),
            Value<double> totalAmount = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoreCartsCompanion(
            localUuid: localUuid,
            label: label,
            partnerId: partnerId,
            partnerName: partnerName,
            startedAt: startedAt,
            status: status,
            odooOrderName: odooOrderName,
            odooOrderId: odooOrderId,
            totalAmount: totalAmount,
            note: note,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String localUuid,
            required String label,
            Value<int?> partnerId = const Value.absent(),
            Value<String> partnerName = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> odooOrderName = const Value.absent(),
            Value<int?> odooOrderId = const Value.absent(),
            Value<double> totalAmount = const Value.absent(),
            Value<String> note = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              StoreCartsCompanion.insert(
            localUuid: localUuid,
            label: label,
            partnerId: partnerId,
            partnerName: partnerName,
            startedAt: startedAt,
            status: status,
            odooOrderName: odooOrderName,
            odooOrderId: odooOrderId,
            totalAmount: totalAmount,
            note: note,
            updatedAt: updatedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StoreCartsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoreCartsTable,
    StoreCart,
    $$StoreCartsTableFilterComposer,
    $$StoreCartsTableOrderingComposer,
    $$StoreCartsTableAnnotationComposer,
    $$StoreCartsTableCreateCompanionBuilder,
    $$StoreCartsTableUpdateCompanionBuilder,
    (StoreCart, BaseReferences<_$AppDatabase, $StoreCartsTable, StoreCart>),
    StoreCart,
    PrefetchHooks Function()>;
typedef $$StoreCartLinesTableCreateCompanionBuilder = StoreCartLinesCompanion
    Function({
  Value<int> id,
  required String cartUuid,
  required int productId,
  required String productName,
  Value<String> defaultCode,
  Value<String> barcode,
  Value<double> quantity,
  Value<double> unitPrice,
  Value<double> discount,
  Value<double> taxPercent,
});
typedef $$StoreCartLinesTableUpdateCompanionBuilder = StoreCartLinesCompanion
    Function({
  Value<int> id,
  Value<String> cartUuid,
  Value<int> productId,
  Value<String> productName,
  Value<String> defaultCode,
  Value<String> barcode,
  Value<double> quantity,
  Value<double> unitPrice,
  Value<double> discount,
  Value<double> taxPercent,
});

class $$StoreCartLinesTableFilterComposer
    extends Composer<_$AppDatabase, $StoreCartLinesTable> {
  $$StoreCartLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cartUuid => $composableBuilder(
      column: $table.cartUuid, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get productId => $composableBuilder(
      column: $table.productId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productName => $composableBuilder(
      column: $table.productName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get defaultCode => $composableBuilder(
      column: $table.defaultCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get taxPercent => $composableBuilder(
      column: $table.taxPercent, builder: (column) => ColumnFilters(column));
}

class $$StoreCartLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $StoreCartLinesTable> {
  $$StoreCartLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cartUuid => $composableBuilder(
      column: $table.cartUuid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get productId => $composableBuilder(
      column: $table.productId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productName => $composableBuilder(
      column: $table.productName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get defaultCode => $composableBuilder(
      column: $table.defaultCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get unitPrice => $composableBuilder(
      column: $table.unitPrice, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get discount => $composableBuilder(
      column: $table.discount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get taxPercent => $composableBuilder(
      column: $table.taxPercent, builder: (column) => ColumnOrderings(column));
}

class $$StoreCartLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $StoreCartLinesTable> {
  $$StoreCartLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get cartUuid =>
      $composableBuilder(column: $table.cartUuid, builder: (column) => column);

  GeneratedColumn<int> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get productName => $composableBuilder(
      column: $table.productName, builder: (column) => column);

  GeneratedColumn<String> get defaultCode => $composableBuilder(
      column: $table.defaultCode, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<double> get unitPrice =>
      $composableBuilder(column: $table.unitPrice, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get taxPercent => $composableBuilder(
      column: $table.taxPercent, builder: (column) => column);
}

class $$StoreCartLinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StoreCartLinesTable,
    StoreCartLine,
    $$StoreCartLinesTableFilterComposer,
    $$StoreCartLinesTableOrderingComposer,
    $$StoreCartLinesTableAnnotationComposer,
    $$StoreCartLinesTableCreateCompanionBuilder,
    $$StoreCartLinesTableUpdateCompanionBuilder,
    (
      StoreCartLine,
      BaseReferences<_$AppDatabase, $StoreCartLinesTable, StoreCartLine>
    ),
    StoreCartLine,
    PrefetchHooks Function()> {
  $$StoreCartLinesTableTableManager(
      _$AppDatabase db, $StoreCartLinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StoreCartLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StoreCartLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StoreCartLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> cartUuid = const Value.absent(),
            Value<int> productId = const Value.absent(),
            Value<String> productName = const Value.absent(),
            Value<String> defaultCode = const Value.absent(),
            Value<String> barcode = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<double> unitPrice = const Value.absent(),
            Value<double> discount = const Value.absent(),
            Value<double> taxPercent = const Value.absent(),
          }) =>
              StoreCartLinesCompanion(
            id: id,
            cartUuid: cartUuid,
            productId: productId,
            productName: productName,
            defaultCode: defaultCode,
            barcode: barcode,
            quantity: quantity,
            unitPrice: unitPrice,
            discount: discount,
            taxPercent: taxPercent,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String cartUuid,
            required int productId,
            required String productName,
            Value<String> defaultCode = const Value.absent(),
            Value<String> barcode = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<double> unitPrice = const Value.absent(),
            Value<double> discount = const Value.absent(),
            Value<double> taxPercent = const Value.absent(),
          }) =>
              StoreCartLinesCompanion.insert(
            id: id,
            cartUuid: cartUuid,
            productId: productId,
            productName: productName,
            defaultCode: defaultCode,
            barcode: barcode,
            quantity: quantity,
            unitPrice: unitPrice,
            discount: discount,
            taxPercent: taxPercent,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StoreCartLinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StoreCartLinesTable,
    StoreCartLine,
    $$StoreCartLinesTableFilterComposer,
    $$StoreCartLinesTableOrderingComposer,
    $$StoreCartLinesTableAnnotationComposer,
    $$StoreCartLinesTableCreateCompanionBuilder,
    $$StoreCartLinesTableUpdateCompanionBuilder,
    (
      StoreCartLine,
      BaseReferences<_$AppDatabase, $StoreCartLinesTable, StoreCartLine>
    ),
    StoreCartLine,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$PricelistsTableTableManager get pricelists =>
      $$PricelistsTableTableManager(_db, _db.pricelists);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$InvoicesTableTableManager get invoices =>
      $$InvoicesTableTableManager(_db, _db.invoices);
  $$VisitConceptsTableTableManager get visitConcepts =>
      $$VisitConceptsTableTableManager(_db, _db.visitConcepts);
  $$PaymentMethodsTableTableManager get paymentMethods =>
      $$PaymentMethodsTableTableManager(_db, _db.paymentMethods);
  $$RouteStopsTableTableManager get routeStops =>
      $$RouteStopsTableTableManager(_db, _db.routeStops);
  $$OrderHistoryTableTableManager get orderHistory =>
      $$OrderHistoryTableTableManager(_db, _db.orderHistory);
  $$OutboxQueueTableTableManager get outboxQueue =>
      $$OutboxQueueTableTableManager(_db, _db.outboxQueue);
  $$SyncMetadataTableTableManager get syncMetadata =>
      $$SyncMetadataTableTableManager(_db, _db.syncMetadata);
  $$StoreCartsTableTableManager get storeCarts =>
      $$StoreCartsTableTableManager(_db, _db.storeCarts);
  $$StoreCartLinesTableTableManager get storeCartLines =>
      $$StoreCartLinesTableTableManager(_db, _db.storeCartLines);
}
