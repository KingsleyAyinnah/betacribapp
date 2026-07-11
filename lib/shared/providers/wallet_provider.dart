import 'package:betacrib_flutter/shared/models/models.dart';
import 'package:betacrib_flutter/shared/providers/api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WalletState {
  final WalletModel? wallet;
  final List<TransactionModel> transactions;
  final bool isLoading;
  final String? errorMessage;

  WalletState({
    this.wallet,
    this.transactions = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  WalletState copyWith({
    WalletModel? wallet,
    List<TransactionModel>? transactions,
    bool? isLoading,
    String? errorMessage,
  }) {
    return WalletState(
      wallet: wallet ?? this.wallet,
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class WalletNotifier extends StateNotifier<WalletState> {
  final Ref _ref;

  WalletNotifier(this._ref) : super(WalletState());

  Future<void> fetchWallet() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.get('/wallet');
      if (response.data['success'] == true) {
        state = state.copyWith(
          wallet: WalletModel.fromJson(response.data['wallet']),
          isLoading: false,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to fetch wallet');
    }
  }

  Future<void> fetchTransactions() async {
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.get('/wallet/transactions');
      if (response.data['success'] == true) {
        final data = response.data['transactions']['data'] as List;
        state = state.copyWith(
          transactions: data.map((json) => TransactionModel.fromJson(json)).toList(),
        );
      }
    } catch (_) {}
  }

  Future<bool> fundWallet(double amount, String reference) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/wallet/fund', data: {
        'amount': amount,
        'reference': reference,
      });

      if (response.data['success'] == true) {
        await fetchWallet();
        await fetchTransactions();
        return true;
      }
      return false;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Funding failed');
      return false;
    }
  }

  Future<bool> setTransactionPin(String pin) async {
    try {
      final dio = _ref.read(dioProvider);
      final response = await dio.post('/wallet/set-pin', data: {'pin': pin});
      return response.data['success'] == true;
    } catch (_) {
      return false;
    }
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, WalletState>((ref) => WalletNotifier(ref));
