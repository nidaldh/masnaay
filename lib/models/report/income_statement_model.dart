class IncomeStatementModel {
  final PeriodModel period;
  final SummaryModel summary;
  final ExpenseDetailsModel expenseDetails;

  IncomeStatementModel({
    required this.period,
    required this.summary,
    required this.expenseDetails,
  });

  factory IncomeStatementModel.fromJson(Map<String, dynamic> json) {
    return IncomeStatementModel(
      period: PeriodModel.fromJson(json['period']),
      summary: SummaryModel.fromJson(json['summary']),
      expenseDetails: ExpenseDetailsModel.fromJson(json['expense_details']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'period': period.toJson(),
      'summary': summary.toJson(),
      'expense_details': expenseDetails.toJson(),
    };
  }
}

class PeriodModel {
  final String startDate;
  final String endDate;

  PeriodModel({
    required this.startDate,
    required this.endDate,
  });

  factory PeriodModel.fromJson(Map<String, dynamic> json) {
    return PeriodModel(
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'start_date': startDate,
      'end_date': endDate,
    };
  }
}

class SummaryModel {
  final num totalRevenue;
  final num totalCostOfSales;
  final num grossProfit;
  final num grossMarginPercentage;
  final num totalExpenses;
  final num netIncome;
  final num netMarginPercentage;
  final int orderCount;

  SummaryModel({
    required this.totalRevenue,
    required this.totalCostOfSales,
    required this.grossProfit,
    required this.grossMarginPercentage,
    required this.totalExpenses,
    required this.netIncome,
    required this.netMarginPercentage,
    required this.orderCount,
  });

  factory SummaryModel.fromJson(Map<String, dynamic> json) {
    return SummaryModel(
      totalRevenue: _parseDouble(json['total_revenue']),
      totalCostOfSales: _parseDouble(json['total_cost_of_sales']),
      grossProfit: _parseDouble(json['gross_profit']),
      grossMarginPercentage: _parseDouble(json['gross_margin_percentage']),
      totalExpenses: _parseDouble(json['total_expenses']),
      netIncome: _parseDouble(json['net_income']),
      netMarginPercentage: _parseDouble(json['net_margin_percentage']),
      orderCount: json['order_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_revenue': totalRevenue,
      'total_cost_of_sales': totalCostOfSales,
      'gross_profit': grossProfit,
      'gross_margin_percentage': grossMarginPercentage,
      'total_expenses': totalExpenses,
      'net_income': netIncome,
      'net_margin_percentage': netMarginPercentage,
      'order_count': orderCount,
    };
  }
}

class ExpenseDetailsModel {
  final List<ExpenseCategoryModel> byCategory;
  final num total;

  ExpenseDetailsModel({
    required this.byCategory,
    required this.total,
  });

  factory ExpenseDetailsModel.fromJson(Map<String, dynamic> json) {
    return ExpenseDetailsModel(
      byCategory: (json['by_category'] as List? ?? [])
          .map((item) => ExpenseCategoryModel.fromJson(item))
          .toList(),
      total: _parseDouble(json['total']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'by_category': byCategory.map((category) => category.toJson()).toList(),
      'total': total,
    };
  }
}

class ExpenseCategoryModel {
  final String category;
  final num totalAmount;
  final num paidAmount;
  final num unpaidAmount;
  final int transactionCount;

  ExpenseCategoryModel({
    required this.category,
    required this.totalAmount,
    required this.paidAmount,
    required this.unpaidAmount,
    required this.transactionCount,
  });

  factory ExpenseCategoryModel.fromJson(Map<String, dynamic> json) {
    return ExpenseCategoryModel(
      category: json['category'] ?? '',
      totalAmount: json['total_amount'] ?? '0.00',
      paidAmount: _parseDouble(json['paid_amount']),
      unpaidAmount: _parseDouble(json['unpaid_amount']),
      transactionCount: json['transaction_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'total_amount': totalAmount,
      'paid_amount': paidAmount,
      'unpaid_amount': unpaidAmount,
      'transaction_count': transactionCount,
    };
  }
}

// Helper function to safely parse numeric values
num _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is int) return value.toDouble();
  if (value is num) return value;
  if (value is String) {
    try {
      return num.parse(value);
    } catch (e) {
      return 0.0;
    }
  }
  return 0.0;
}
