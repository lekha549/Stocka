import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/expiry_alert.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/stock_alert.dart';
import '../../domain/entities/stock_movement.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../../domain/usecases/adjust_stock.dart';
import '../../domain/usecases/delete_product.dart';
import '../../domain/usecases/get_inventory_summary.dart';
import '../../domain/usecases/get_movements.dart';
import '../../domain/usecases/get_products.dart';
import '../../domain/usecases/save_product.dart';

/// Reactive presentation controller coordinating Stocka state and use cases.
class InventoryController extends ChangeNotifier {
  InventoryController({
    required this._repository,
    required this._prefs,
    required this._getProducts,
    required this._getMovements,
    required this._saveProduct,
    required this._deleteProduct,
    required this._adjustStock,
    required this._getSummary,
  }) {
    _themeMode = _loadThemeMode();
    _lowStockAlertsEnabled =
        _prefs.getBool(AppConstants.lowStockAlertsEnabledKey) ?? true;
    _expiryAlertsEnabled =
        _prefs.getBool(AppConstants.expiryAlertsEnabledKey) ?? true;
    _expiryWarningDays = _prefs.getInt(AppConstants.expiryWarningDaysKey) ??
        AppConstants.expiryWarningDays;
  }

  final InventoryRepository _repository;
  final SharedPreferences _prefs;
  final GetProducts _getProducts;
  final GetMovements _getMovements;
  final SaveProduct _saveProduct;
  final DeleteProduct _deleteProduct;
  final AdjustStock _adjustStock;
  final GetInventorySummary _getSummary;

  List<Product> _products = [];
  List<StockMovement> _movements = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategory = 'All';
  StockStatus? _statusFilter;
  bool _expiredOnly = false;
  bool _expiringSoonOnly = false;
  MovementType? _movementFilter;
  String _movementSearchQuery = '';
  ThemeMode _themeMode = ThemeMode.system;
  List<StockAlert> _stockAlerts = [];
  bool _stockAlertsLoaded = false;
  bool _lowStockAlertsEnabled = true;
  StockAlert? _pendingAlertNotice;
  List<ExpiryAlert> _expiryAlerts = [];
  bool _expiryAlertsLoaded = false;
  bool _expiryAlertsEnabled = true;
  int _expiryWarningDays = AppConstants.expiryWarningDays;
  ExpiryAlert? _pendingExpiryAlertNotice;

  List<Product> get products => List.unmodifiable(_products);
  List<StockMovement> get movements => List.unmodifiable(_movements);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  StockStatus? get statusFilter => _statusFilter;
  bool get expiredOnly => _expiredOnly;
  bool get expiringSoonOnly => _expiringSoonOnly;
  MovementType? get movementFilter => _movementFilter;
  String get movementSearchQuery => _movementSearchQuery;
  ThemeMode get themeMode => _themeMode;

  InventorySummary get summary => _getSummary(
        _products,
        expiryWarningDays: _expiryWarningDays,
      );

  List<String> get availableCategories =>
      const ['All', ...AppConstants.categories];

  List<Product> get expiredProducts =>
      _products.where((p) => p.isExpired).toList();

  List<Product> get expiringSoonProducts {
    final list = _products
        .where((p) => p.isExpiringWithinDays(_expiryWarningDays))
        .toList();
    list.sort(
      (a, b) => (a.daysUntilExpiry ?? 0).compareTo(b.daysUntilExpiry ?? 0),
    );
    return list;
  }

  bool isProductExpiringSoon(Product product) =>
      product.isExpiringWithinDays(_expiryWarningDays);

  List<Product> get alertProducts => _products
      .where((p) => p.isExpired || p.status != StockStatus.inStock)
      .toList()
    ..sort((a, b) {
      if (a.isExpired != b.isExpired) return a.isExpired ? -1 : 1;
      return a.quantity.compareTo(b.quantity);
    });

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _selectedCategory != 'All' ||
      _statusFilter != null ||
      _expiredOnly ||
      _expiringSoonOnly;

  int get activeFilterCount =>
      (_selectedCategory != 'All' ? 1 : 0) +
      (_statusFilter != null || _expiredOnly || _expiringSoonOnly ? 1 : 0);

  bool get lowStockAlertsEnabled => _lowStockAlertsEnabled;

  List<StockAlert> get stockAlerts => List.unmodifiable(
        _stockAlerts.where((a) => !a.isDismissed),
      );

  List<StockAlert> get activeStockAlerts => List.unmodifiable(
        _stockAlerts.where((a) => !a.isDismissed && !a.isResolved),
      );

  int get activeStockAlertCount =>
      _stockAlerts.where((a) => !a.isDismissed && !a.isResolved).length;

  int get unreadStockAlertCount => _stockAlerts
      .where((a) => !a.isDismissed && !a.isResolved && !a.isRead)
      .length;

  StockAlert? get pendingAlertNotice => _pendingAlertNotice;

  StockAlert? consumePendingAlertNotice() {
    final alert = _pendingAlertNotice;
    _pendingAlertNotice = null;
    return alert;
  }

  List<StockAlert> stockAlertsForProduct(String productId) =>
      List.unmodifiable(
        _stockAlerts.where(
          (a) => a.productId == productId && !a.isDismissed,
        ),
      );

  bool get expiryAlertsEnabled => _expiryAlertsEnabled;
  int get expiryWarningDays => _expiryWarningDays;

  List<ExpiryAlert> get expiryAlerts =>
      _sortedExpiryView(_expiryAlerts.where((a) => !a.isDismissed));

  List<ExpiryAlert> get activeExpiryAlerts => _sortedExpiryView(
        _expiryAlerts.where((a) => !a.isDismissed && !a.isResolved),
      );

  int get activeExpiryAlertCount => _expiryAlerts
      .where((a) => !a.isDismissed && !a.isResolved)
      .length;

  int get activeExpiredAlertCount => _expiryAlerts
      .where(
        (a) =>
            !a.isDismissed &&
            !a.isResolved &&
            a.type == ExpiryAlertType.expired,
      )
      .length;

  int get activeExpiringSoonAlertCount => _expiryAlerts
      .where(
        (a) =>
            !a.isDismissed &&
            !a.isResolved &&
            a.type == ExpiryAlertType.expiringSoon,
      )
      .length;

  int get unreadExpiryAlertCount => _expiryAlerts
      .where((a) => !a.isDismissed && !a.isResolved && !a.isRead)
      .length;

  int get totalUnreadAlertCount =>
      unreadStockAlertCount + unreadExpiryAlertCount;

  ExpiryAlert? get pendingExpiryAlertNotice => _pendingExpiryAlertNotice;

  ExpiryAlert? consumePendingExpiryAlertNotice() {
    final alert = _pendingExpiryAlertNotice;
    _pendingExpiryAlertNotice = null;
    return alert;
  }

  List<ExpiryAlert> expiryAlertsForProduct(String productId) =>
      List.unmodifiable(
        _expiryAlerts.where(
          (a) => a.productId == productId && !a.isDismissed,
        ),
      );

  List<Product> get filteredProducts {
    final tokens = _searchQuery
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    return _products.where((product) {
      final normalizedCategory = CategoryCatalog.normalize(product.category);
      final matchesCategory = _selectedCategory == 'All' ||
          normalizedCategory == _selectedCategory;
      final matchesStatus = _expiredOnly
          ? product.isExpired
          : _expiringSoonOnly
              ? product.isExpiringWithinDays(_expiryWarningDays)
              : _statusFilter == null || product.status == _statusFilter;
      final haystack = [
        product.name,
        product.sku,
        product.category,
        normalizedCategory,
        product.supplier,
        product.location,
      ].join(' ').toLowerCase();
      final matchesQuery =
          tokens.isEmpty || tokens.every(haystack.contains);
      return matchesCategory && matchesStatus && matchesQuery;
    }).toList();
  }

  List<StockMovement> get filteredMovements {
    final tokens = _movementSearchQuery
        .trim()
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty)
        .toList();
    return _movements.where((m) {
      final matchesType = _movementFilter == null || m.type == _movementFilter;
      final haystack = [
        m.productName,
        m.productSku,
        m.reason,
        m.type.label,
      ].join(' ').toLowerCase();
      final matchesQuery =
          tokens.isEmpty || tokens.every(haystack.contains);
      return matchesType && matchesQuery;
    }).toList();
  }

  bool get hasActiveMovementFilters =>
      _movementFilter != null || _movementSearchQuery.trim().isNotEmpty;

  int get stockInUnits => _movements
      .where((m) => m.type == MovementType.stockIn)
      .fold(0, (sum, m) => sum + m.quantityChanged);

  int get stockOutUnits => _movements
      .where((m) => m.type == MovementType.stockOut)
      .fold(0, (sum, m) => sum + m.quantityChanged);

  int get stockInTransactionCount =>
      _movements.where((m) => m.type == MovementType.stockIn).length;

  int get stockOutTransactionCount =>
      _movements.where((m) => m.type == MovementType.stockOut).length;

  List<StockMovement> movementsForProduct(String productId) => _movements
      .where((m) => m.productId == productId)
      .toList(growable: false);

  Product? findById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  Future<void> loadAll() => _loadAllInternal();

  Future<void> _loadAllInternal({
    String? changedProductId,
    Product? before,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _getProducts(),
        _getMovements(),
      ]);
      _products = results[0] as List<Product>;
      _movements = results[1] as List<StockMovement>;
      await _syncStockAlerts(
        changedProductId: changedProductId,
        before: before,
      );
      await _syncExpiryAlerts(
        changedProductId: changedProductId,
        before: before,
      );
    } catch (e) {
      _errorMessage = 'Failed to load inventory: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCategory(String category) {
    final next =
        category == 'All' ? 'All' : CategoryCatalog.normalize(category);
    if (_selectedCategory == next) return;
    _selectedCategory = next;
    notifyListeners();
  }

  void setStatusFilter(StockStatus? status) {
    if (_statusFilter == status && !_expiredOnly && !_expiringSoonOnly) return;
    _statusFilter = status;
    _expiredOnly = false;
    _expiringSoonOnly = false;
    notifyListeners();
  }

  void setExpiredOnly(bool value) {
    if (_expiredOnly == value && (value || (_statusFilter == null && !_expiringSoonOnly))) {
      return;
    }
    _expiredOnly = value;
    if (value) {
      _statusFilter = null;
      _expiringSoonOnly = false;
    }
    notifyListeners();
  }

  void setExpiringSoonOnly(bool value) {
    if (_expiringSoonOnly == value &&
        (value || (_statusFilter == null && !_expiredOnly))) {
      return;
    }
    _expiringSoonOnly = value;
    if (value) {
      _statusFilter = null;
      _expiredOnly = false;
    }
    notifyListeners();
  }

  void setMovementFilter(MovementType? type) {
    if (_movementFilter == type) return;
    _movementFilter = type;
    notifyListeners();
  }

  void setMovementSearchQuery(String query) {
    if (_movementSearchQuery == query) return;
    _movementSearchQuery = query;
    notifyListeners();
  }

  void clearMovementFilters() {
    if (_movementFilter == null && _movementSearchQuery.isEmpty) return;
    _movementFilter = null;
    _movementSearchQuery = '';
    notifyListeners();
  }

  void clearInventoryFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _statusFilter = null;
    _expiredOnly = false;
    _expiringSoonOnly = false;
    notifyListeners();
  }

  Future<Product?> saveProduct(Product product) async {
    _pendingAlertNotice = null;
    _pendingExpiryAlertNotice = null;
    try {
      final before = findById(product.id);
      final saved = await _saveProduct(product);
      await _loadAllInternal(changedProductId: saved.id, before: before);
      return saved;
    } on Failure catch (f) {
      _errorMessage = f.message;
      notifyListeners();
      return null;
    } catch (e) {
      _errorMessage = 'Could not save product: $e';
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    try {
      await _deleteProduct(productId);
      await _loadAllInternal();
      return true;
    } catch (e) {
      _errorMessage = 'Could not delete product: $e';
      notifyListeners();
      return false;
    }
  }

  Future<String?> adjustStock({
    required String productId,
    required MovementType type,
    required int amount,
    String reason = '',
  }) async {
    _pendingAlertNotice = null;
    _pendingExpiryAlertNotice = null;
    try {
      final before = findById(productId);
      await _adjustStock(
        productId: productId,
        type: type,
        amount: amount,
        reason: reason,
      );
      await _loadAllInternal(changedProductId: productId, before: before);
      return null;
    } on Failure catch (f) {
      return f.message;
    } catch (e) {
      return 'Could not adjust stock: $e';
    }
  }

  Future<void> setLowStockAlertsEnabled(bool enabled) async {
    if (_lowStockAlertsEnabled == enabled) return;
    _lowStockAlertsEnabled = enabled;
    await _prefs.setBool(AppConstants.lowStockAlertsEnabledKey, enabled);
    if (!enabled) _pendingAlertNotice = null;
    await _syncStockAlerts();
    notifyListeners();
  }

  Future<void> markStockAlertRead(String alertId) async {
    final index = _stockAlerts.indexWhere((a) => a.id == alertId);
    if (index < 0 || _stockAlerts[index].isRead) return;
    _stockAlerts[index] = _stockAlerts[index].copyWith(isRead: true);
    await _persistStockAlerts();
    notifyListeners();
  }

  Future<void> markAllStockAlertsRead() async {
    var changed = false;
    for (var i = 0; i < _stockAlerts.length; i++) {
      if (!_stockAlerts[i].isRead) {
        _stockAlerts[i] = _stockAlerts[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;
    await _persistStockAlerts();
    notifyListeners();
  }

  Future<void> dismissStockAlert(String alertId) async {
    final index = _stockAlerts.indexWhere((a) => a.id == alertId);
    if (index < 0) return;
    _stockAlerts[index] = _stockAlerts[index].copyWith(
      isDismissed: true,
      isRead: true,
    );
    await _persistStockAlerts();
    notifyListeners();
  }

  Future<void> clearResolvedStockAlerts() async {
    _stockAlerts.removeWhere((a) => a.isResolved || a.isDismissed);
    await _persistStockAlerts();
    notifyListeners();
  }

  Future<void> setExpiryAlertsEnabled(bool enabled) async {
    if (_expiryAlertsEnabled == enabled) return;
    _expiryAlertsEnabled = enabled;
    await _prefs.setBool(AppConstants.expiryAlertsEnabledKey, enabled);
    if (!enabled) _pendingExpiryAlertNotice = null;
    await _syncExpiryAlerts();
    notifyListeners();
  }

  Future<void> setExpiryWarningDays(int days) async {
    if (days <= 0 || _expiryWarningDays == days) return;
    _expiryWarningDays = days;
    await _prefs.setInt(AppConstants.expiryWarningDaysKey, days);
    await _syncExpiryAlerts();
    notifyListeners();
  }

  Future<void> markExpiryAlertRead(String alertId) async {
    final index = _expiryAlerts.indexWhere((a) => a.id == alertId);
    if (index < 0 || _expiryAlerts[index].isRead) return;
    _expiryAlerts[index] = _expiryAlerts[index].copyWith(isRead: true);
    await _persistExpiryAlerts();
    notifyListeners();
  }

  Future<void> markAllExpiryAlertsRead() async {
    var changed = false;
    for (var i = 0; i < _expiryAlerts.length; i++) {
      if (!_expiryAlerts[i].isRead) {
        _expiryAlerts[i] = _expiryAlerts[i].copyWith(isRead: true);
        changed = true;
      }
    }
    if (!changed) return;
    await _persistExpiryAlerts();
    notifyListeners();
  }

  Future<void> dismissExpiryAlert(String alertId) async {
    final index = _expiryAlerts.indexWhere((a) => a.id == alertId);
    if (index < 0) return;
    _expiryAlerts[index] = _expiryAlerts[index].copyWith(
      isDismissed: true,
      isRead: true,
    );
    await _persistExpiryAlerts();
    notifyListeners();
  }

  Future<void> clearResolvedExpiryAlerts() async {
    _expiryAlerts.removeWhere((a) => a.isResolved || a.isDismissed);
    await _persistExpiryAlerts();
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    _stockAlerts = [];
    _stockAlertsLoaded = true;
    _pendingAlertNotice = null;
    await _persistStockAlerts();
    _expiryAlerts = [];
    _expiryAlertsLoaded = true;
    _pendingExpiryAlertNotice = null;
    await _persistExpiryAlerts();
    _expiryAlertsEnabled = true;
    _expiryWarningDays = AppConstants.expiryWarningDays;
    await _prefs.setBool(AppConstants.expiryAlertsEnabledKey, true);
    await _prefs.setInt(
      AppConstants.expiryWarningDaysKey,
      AppConstants.expiryWarningDays,
    );
    await _repository.resetDemoData();
    clearInventoryFilters();
    await _loadAllInternal();
  }

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    clearInventoryFilters();
    await loadAll();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString(AppConstants.themeModeStorageKey, mode.name);
    notifyListeners();
  }

  Future<void> toggleThemeMode() async {
    final next =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(next);
  }

  void _loadStockAlertsOnce() {
    if (_stockAlertsLoaded) return;
    _stockAlertsLoaded = true;
    final raw = _prefs.getString(AppConstants.stockAlertsStorageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _stockAlerts = decoded
          .map((e) => StockAlert.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      _stockAlerts = [];
    }
    _sortStockAlerts();
  }

  void _sortStockAlerts() {
    _stockAlerts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  void _replaceStockAlert(StockAlert updated) {
    final index = _stockAlerts.indexWhere((a) => a.id == updated.id);
    if (index >= 0) _stockAlerts[index] = updated;
  }

  Future<void> _persistStockAlerts() async {
    await _prefs.setString(
      AppConstants.stockAlertsStorageKey,
      jsonEncode(_stockAlerts.map((a) => a.toJson()).toList()),
    );
  }

  StockAlert _buildStockAlert(Product product) {
    final now = DateTime.now();
    return StockAlert(
      id: 'alr-${now.microsecondsSinceEpoch}-${product.id}',
      productId: product.id,
      productName: product.name,
      productSku: product.sku,
      type: product.status == StockStatus.outOfStock
          ? StockAlertType.outOfStock
          : StockAlertType.lowStock,
      quantity: product.quantity,
      reorderLevel: product.reorderLevel,
      unit: product.unit,
      createdAt: now,
    );
  }

  Future<void> _syncStockAlerts({
    String? changedProductId,
    Product? before,
  }) async {
    _loadStockAlertsOnce();
    var dirty = false;

    final validProductIds = _products.map((p) => p.id).toSet();
    final originalCount = _stockAlerts.length;
    _stockAlerts.removeWhere((a) => !validProductIds.contains(a.productId));
    if (_stockAlerts.length != originalCount) dirty = true;

    for (final product in _products) {
      final active = _stockAlerts
          .where(
            (a) =>
                a.productId == product.id &&
                !a.isResolved &&
                !a.isDismissed,
          )
          .toList();

      if (product.status == StockStatus.inStock) {
        for (final alert in active) {
          _replaceStockAlert(alert.copyWith(isResolved: true, isRead: true));
          dirty = true;
        }
        continue;
      }

      final targetType = product.status == StockStatus.outOfStock
          ? StockAlertType.outOfStock
          : StockAlertType.lowStock;
      if (active.isNotEmpty) {
        final existing = active.first;
        if (existing.quantity != product.quantity ||
            existing.reorderLevel != product.reorderLevel ||
            existing.type != targetType ||
            existing.productName != product.name) {
          _replaceStockAlert(
            existing.copyWith(
              type: targetType,
              quantity: product.quantity,
              reorderLevel: product.reorderLevel,
              unit: product.unit,
              productName: product.name,
              productSku: product.sku,
            ),
          );
          dirty = true;
        }
      }
    }

    if (changedProductId != null) {
      final after = findById(changedProductId);
      if (after != null &&
          _lowStockAlertsEnabled &&
          after.status != StockStatus.inStock) {
        final crossed = before == null ||
            before.status == StockStatus.inStock ||
            (before.status == StockStatus.lowStock &&
                after.status == StockStatus.outOfStock);
        if (crossed) {
          final active = _stockAlerts
              .where(
                (a) =>
                    a.productId == after.id &&
                    !a.isResolved &&
                    !a.isDismissed,
              )
              .toList();
          final StockAlert alert;
          if (active.isNotEmpty) {
            alert = active.first.copyWith(
              type: after.status == StockStatus.outOfStock
                  ? StockAlertType.outOfStock
                  : StockAlertType.lowStock,
              quantity: after.quantity,
              reorderLevel: after.reorderLevel,
              unit: after.unit,
              productName: after.name,
              productSku: after.sku,
              createdAt: DateTime.now(),
              isRead: false,
            );
            _stockAlerts.removeWhere((a) => a.id == alert.id);
            _stockAlerts.insert(0, alert);
          } else {
            alert = _buildStockAlert(after);
            _stockAlerts.insert(0, alert);
          }
          _pendingAlertNotice = alert;
          dirty = true;
        }
      }
    }

    if (_lowStockAlertsEnabled) {
      for (final product in _products) {
        if (product.status == StockStatus.inStock) continue;
        if (changedProductId != null && product.id == changedProductId) {
          continue;
        }
        final hasAnyRecord =
            _stockAlerts.any((a) => a.productId == product.id);
        if (!hasAnyRecord) {
          _stockAlerts.insert(0, _buildStockAlert(product));
          dirty = true;
        }
      }
    }

    if (dirty) {
      _sortStockAlerts();
      await _persistStockAlerts();
    }
  }

  List<ExpiryAlert> _sortedExpiryView(Iterable<ExpiryAlert> source) {
    final list = source.toList();
    list.sort((a, b) {
      if (a.isResolved != b.isResolved) return a.isResolved ? 1 : -1;
      if (a.type != b.type) {
        return a.type == ExpiryAlertType.expired ? -1 : 1;
      }
      final dayCmp = a.daysRemaining.compareTo(b.daysRemaining);
      if (dayCmp != 0) return dayCmp;
      return b.createdAt.compareTo(a.createdAt);
    });
    return List.unmodifiable(list);
  }

  void _loadExpiryAlertsOnce() {
    if (_expiryAlertsLoaded) return;
    _expiryAlertsLoaded = true;
    final raw = _prefs.getString(AppConstants.expiryAlertsStorageKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      _expiryAlerts = decoded
          .map(
            (e) => ExpiryAlert.fromJson(Map<String, dynamic>.from(e as Map)),
          )
          .toList();
    } catch (_) {
      _expiryAlerts = [];
    }
  }

  void _replaceExpiryAlert(ExpiryAlert updated) {
    final index = _expiryAlerts.indexWhere((a) => a.id == updated.id);
    if (index >= 0) _expiryAlerts[index] = updated;
  }

  Future<void> _persistExpiryAlerts() async {
    await _prefs.setString(
      AppConstants.expiryAlertsStorageKey,
      jsonEncode(_expiryAlerts.map((a) => a.toJson()).toList()),
    );
  }

  ExpiryAlert _buildExpiryAlert(Product product) {
    return ExpiryAlert(
      id: 'exp-${DateTime.now().microsecondsSinceEpoch}-${product.id}',
      productId: product.id,
      productName: product.name,
      productSku: product.sku,
      type: product.isExpired
          ? ExpiryAlertType.expired
          : ExpiryAlertType.expiringSoon,
      quantity: product.quantity,
      unit: product.unit,
      expiryDate: product.expiryDate!,
      daysRemaining: product.daysUntilExpiry ?? 0,
      windowDays: _expiryWarningDays,
      createdAt: DateTime.now(),
    );
  }

  bool _needsExpiryAttention(Product product) =>
      product.expiryDate != null &&
      (product.isExpired ||
          product.isExpiringWithinDays(_expiryWarningDays));

  Future<void> _syncExpiryAlerts({
    String? changedProductId,
    Product? before,
  }) async {
    _loadExpiryAlertsOnce();
    var dirty = false;

    final validProductIds = _products.map((p) => p.id).toSet();
    final originalCount = _expiryAlerts.length;
    _expiryAlerts.removeWhere((a) => !validProductIds.contains(a.productId));
    if (_expiryAlerts.length != originalCount) dirty = true;

    for (final product in _products) {
      final active = _expiryAlerts
          .where(
            (a) =>
                a.productId == product.id &&
                !a.isResolved &&
                !a.isDismissed,
          )
          .toList();

      if (!_needsExpiryAttention(product)) {
        for (final alert in active) {
          _replaceExpiryAlert(alert.copyWith(isResolved: true, isRead: true));
          dirty = true;
        }
        continue;
      }

      final targetType = product.isExpired
          ? ExpiryAlertType.expired
          : ExpiryAlertType.expiringSoon;
      final daysRemaining = product.daysUntilExpiry ?? 0;
      if (active.isNotEmpty) {
        final existing = active.first;
        if (existing.type != targetType ||
            existing.quantity != product.quantity ||
            existing.unit != product.unit ||
            existing.expiryDate != product.expiryDate ||
            existing.daysRemaining != daysRemaining ||
            existing.windowDays != _expiryWarningDays ||
            existing.productName != product.name ||
            existing.productSku != product.sku) {
          _replaceExpiryAlert(
            existing.copyWith(
              type: targetType,
              quantity: product.quantity,
              unit: product.unit,
              expiryDate: product.expiryDate,
              daysRemaining: daysRemaining,
              windowDays: _expiryWarningDays,
              productName: product.name,
              productSku: product.sku,
            ),
          );
          dirty = true;
        }
      }
    }

    if (changedProductId != null) {
      final after = findById(changedProductId);
      if (after != null &&
          _expiryAlertsEnabled &&
          _needsExpiryAttention(after)) {
        final crossed = before == null ||
            before.expiryDate != after.expiryDate ||
            !_needsExpiryAttention(before) ||
            (!before.isExpired && after.isExpired);
        if (crossed) {
          final active = _expiryAlerts
              .where(
                (a) =>
                    a.productId == after.id &&
                    !a.isResolved &&
                    !a.isDismissed,
              )
              .toList();
          final ExpiryAlert alert;
          if (active.isNotEmpty) {
            alert = active.first.copyWith(
              type: after.isExpired
                  ? ExpiryAlertType.expired
                  : ExpiryAlertType.expiringSoon,
              quantity: after.quantity,
              unit: after.unit,
              expiryDate: after.expiryDate,
              daysRemaining: after.daysUntilExpiry ?? 0,
              windowDays: _expiryWarningDays,
              productName: after.name,
              productSku: after.sku,
              createdAt: DateTime.now(),
              isRead: false,
            );
            _replaceExpiryAlert(alert);
          } else {
            alert = _buildExpiryAlert(after);
            _expiryAlerts.insert(0, alert);
          }
          _pendingExpiryAlertNotice = alert;
          dirty = true;
        }
      }
    }

    if (_expiryAlertsEnabled) {
      for (final product in _products) {
        if (!_needsExpiryAttention(product)) continue;
        if (changedProductId != null && product.id == changedProductId) {
          continue;
        }
        final hasActive = _expiryAlerts.any(
          (a) => a.productId == product.id && !a.isResolved && !a.isDismissed,
        );
        final hasDismissed = _expiryAlerts.any(
          (a) => a.productId == product.id && a.isDismissed,
        );
        if (!hasActive && !hasDismissed) {
          _expiryAlerts.insert(0, _buildExpiryAlert(product));
          dirty = true;
        }
      }
    }

    if (dirty) {
      await _persistExpiryAlerts();
    }
  }

  ThemeMode _loadThemeMode() {
    final raw = _prefs.getString(AppConstants.themeModeStorageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
