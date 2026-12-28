import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/category_catalog.dart';
import '../../../../core/error/failures.dart';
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
  MovementType? _movementFilter;
  String _movementSearchQuery = '';
  ThemeMode _themeMode = ThemeMode.system;
  List<StockAlert> _stockAlerts = [];
  bool _stockAlertsLoaded = false;
  bool _lowStockAlertsEnabled = true;
  StockAlert? _pendingAlertNotice;

  List<Product> get products => List.unmodifiable(_products);
  List<StockMovement> get movements => List.unmodifiable(_movements);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  StockStatus? get statusFilter => _statusFilter;
  bool get expiredOnly => _expiredOnly;
  MovementType? get movementFilter => _movementFilter;
  String get movementSearchQuery => _movementSearchQuery;
  ThemeMode get themeMode => _themeMode;

  InventorySummary get summary => _getSummary(_products);

  List<String> get availableCategories =>
      const ['All', ...AppConstants.categories];

  List<Product> get expiredProducts =>
      _products.where((p) => p.isExpired).toList();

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
      _expiredOnly;

  int get activeFilterCount =>
      (_selectedCategory != 'All' ? 1 : 0) +
      (_statusFilter != null || _expiredOnly ? 1 : 0);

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
    if (_statusFilter == status && !_expiredOnly) return;
    _statusFilter = status;
    _expiredOnly = false;
    notifyListeners();
  }

  void setExpiredOnly(bool value) {
    if (_expiredOnly == value && (value || _statusFilter == null)) return;
    _expiredOnly = value;
    if (value) _statusFilter = null;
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
    notifyListeners();
  }

  Future<Product?> saveProduct(Product product) async {
    _pendingAlertNotice = null;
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

  Future<void> resetDemoData() async {
    _stockAlerts = [];
    _stockAlertsLoaded = true;
    _pendingAlertNotice = null;
    await _persistStockAlerts();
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

  ThemeMode _loadThemeMode() {
    final raw = _prefs.getString(AppConstants.themeModeStorageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }
}
