enum BudgetPeriod { weekly, monthly, quarterly, annual, custom }

String budgetPeriodLabel(BudgetPeriod period) {
  switch (period) {
    case BudgetPeriod.weekly:
      return 'Weekly';
    case BudgetPeriod.monthly:
      return 'Monthly';
    case BudgetPeriod.quarterly:
      return 'Quarterly';
    case BudgetPeriod.annual:
      return 'Annual';
    case BudgetPeriod.custom:
      return 'Custom';
  }
}
