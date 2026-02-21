import Expense from "../models/expense.model.js";
import Group from "../models/group.model.js";

export async function createExpense(req, res) {
  try {
    const { description, amount, category, group, splitType, splits, date } = req.body;

    const grp = await Group.findById(group);
    if (!grp) return res.status(404).json({ message: "Group not found" });

    let expenseSplits = splits;
    if (!splits || splits.length === 0) {
      const memberIds = grp.members.map(m => m.user);
      const splitAmount = amount / memberIds.length;
      expenseSplits = memberIds.map(uid => ({
        user: uid,
        amount: splitAmount,
        settled: uid.toString() === req.userId,
      }));
    }

    const expense = new Expense({
      description,
      amount,
      category,
      paidBy: req.userId,
      group,
      splitType: splitType || 'equal',
      splits: expenseSplits,
      date: date || Date.now(),
    });
    await expense.save();

    const populated = await Expense.findById(expense._id)
      .populate('paidBy', 'fullname username email')
      .populate('splits.user', 'fullname username email')
      .populate('group', 'name');

    res.status(201).json({ message: "Expense created", expense: populated });
  } catch (err) {
    res.status(500).json({ message: "Failed to create expense" });
  }
}

export async function getExpenses(req, res) {
  try {
    const { groupId } = req.query;
    const filter = {};
    if (groupId) {
      filter.group = groupId;
    } else {
      const groups = await Group.find({ 'members.user': req.userId }).select('_id');
      filter.group = { $in: groups.map(g => g._id) };
    }

    const expenses = await Expense.find(filter)
      .populate('paidBy', 'fullname username email')
      .populate('splits.user', 'fullname username email')
      .populate('group', 'name')
      .sort({ date: -1 });

    res.json({ expenses });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch expenses" });
  }
}

export async function getExpenseById(req, res) {
  try {
    const expense = await Expense.findById(req.params.id)
      .populate('paidBy', 'fullname username email')
      .populate('splits.user', 'fullname username email')
      .populate('group', 'name');
    if (!expense) return res.status(404).json({ message: "Expense not found" });
    res.json({ expense });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch expense" });
  }
}

export async function updateExpense(req, res) {
  try {
    const { description, amount, category, splitType, splits, date } = req.body;
    const expense = await Expense.findOneAndUpdate(
      { _id: req.params.id, paidBy: req.userId },
      { description, amount, category, splitType, splits, date },
      { new: true }
    ).populate('paidBy', 'fullname username email')
     .populate('splits.user', 'fullname username email')
     .populate('group', 'name');

    if (!expense) return res.status(404).json({ message: "Expense not found or not authorized" });
    res.json({ message: "Expense updated", expense });
  } catch (err) {
    res.status(500).json({ message: "Failed to update expense" });
  }
}

export async function deleteExpense(req, res) {
  try {
    const expense = await Expense.findOneAndDelete({
      _id: req.params.id,
      paidBy: req.userId,
    });
    if (!expense) return res.status(404).json({ message: "Expense not found or not authorized" });
    res.json({ message: "Expense deleted" });
  } catch (err) {
    res.status(500).json({ message: "Failed to delete expense" });
  }
}

export async function settleExpense(req, res) {
  try {
    const { splitUserId } = req.body;
    const expense = await Expense.findById(req.params.id);
    if (!expense) return res.status(404).json({ message: "Expense not found" });

    const split = expense.splits.find(s => s.user.toString() === splitUserId);
    if (!split) return res.status(404).json({ message: "Split not found for this user" });

    split.settled = true;
    await expense.save();

    const populated = await Expense.findById(expense._id)
      .populate('paidBy', 'fullname username email')
      .populate('splits.user', 'fullname username email')
      .populate('group', 'name');

    res.json({ message: "Split settled", expense: populated });
  } catch (err) {
    res.status(500).json({ message: "Failed to settle expense" });
  }
}

export async function getAnalytics(req, res) {
  try {
    const { days } = req.query;
    const groups = await Group.find({ 'members.user': req.userId }).select('_id');
    const groupIds = groups.map(g => g._id);

    const dateFilter = {};
    if (days && Number(days) > 0) {
      dateFilter.date = { $gte: new Date(Date.now() - Number(days) * 24 * 60 * 60 * 1000) };
    }

    const expenses = await Expense.find({
      group: { $in: groupIds },
      ...dateFilter,
    }).populate('paidBy', 'fullname username')
      .populate('splits.user', 'fullname username')
      .populate('group', 'name');

    // Category breakdown
    const categoryBreakdown = {};
    const participantBreakdown = {};
    const monthlyTrends = {};
    let totalSpent = 0;
    const topExpenses = [];

    for (const expense of expenses) {
      totalSpent += expense.amount;

      // Category
      const cat = expense.category || 'Other';
      categoryBreakdown[cat] = (categoryBreakdown[cat] || 0) + expense.amount;

      // Participant (paidBy)
      const payer = expense.paidBy?.fullname || expense.paidBy?.username || 'Unknown';
      participantBreakdown[payer] = (participantBreakdown[payer] || 0) + expense.amount;

      // Monthly trends
      const monthKey = `${expense.date.getFullYear()}-${String(expense.date.getMonth() + 1).padStart(2, '0')}`;
      monthlyTrends[monthKey] = (monthlyTrends[monthKey] || 0) + expense.amount;

      topExpenses.push({
        title: expense.description,
        amount: expense.amount,
        category: expense.category,
        date: expense.date,
      });
    }

    topExpenses.sort((a, b) => b.amount - a.amount);

    res.json({
      totalSpent,
      totalExpenses: expenses.length,
      activeGroups: groupIds.length,
      categoryBreakdown,
      participantBreakdown,
      monthlyTrends,
      topExpenses: topExpenses.slice(0, 5),
    });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch analytics" });
  }
}
