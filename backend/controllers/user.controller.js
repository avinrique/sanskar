import User from "../models/user.model.js";
import Group from "../models/group.model.js";
import Expense from "../models/expense.model.js";

export async function getProfile(req, res) {
  try {
    const user = await User.findById(req.userId).select('-password');
    if (!user) return res.status(404).json({ message: "User not found" });
    res.json({ user });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch profile" });
  }
}

export async function updateProfile(req, res) {
  try {
    const { fullname, phoneNumber, profilePicture } = req.body;
    const updates = {};
    if (fullname !== undefined) updates.fullname = fullname;
    if (phoneNumber !== undefined) updates.phoneNumber = phoneNumber;
    if (profilePicture !== undefined) updates.profilePicture = profilePicture;

    const user = await User.findByIdAndUpdate(req.userId, updates, { new: true }).select('-password');
    if (!user) return res.status(404).json({ message: "User not found" });
    res.json({ message: "Profile updated", user });
  } catch (err) {
    res.status(500).json({ message: "Failed to update profile" });
  }
}

export async function searchUsers(req, res) {
  try {
    const { q } = req.query;
    if (!q || q.length < 2) return res.json({ users: [] });

    const users = await User.find({
      _id: { $ne: req.userId },
      $or: [
        { username: { $regex: q, $options: 'i' } },
        { email: { $regex: q, $options: 'i' } },
        { fullname: { $regex: q, $options: 'i' } },
      ],
    }).select('fullname username email profilePicture').limit(10);

    res.json({ users });
  } catch (err) {
    res.status(500).json({ message: "Failed to search users" });
  }
}

export async function getBalances(req, res) {
  try {
    const groups = await Group.find({ 'members.user': req.userId }).select('_id');
    const groupIds = groups.map(g => g._id);

    const expenses = await Expense.find({
      group: { $in: groupIds },
    }).populate('paidBy', 'fullname username')
      .populate('splits.user', 'fullname username');

    let youOwe = 0;
    let youAreOwed = 0;
    let settled = 0;

    for (const expense of expenses) {
      if (expense.paidBy._id.toString() === req.userId) {
        // I paid — others owe me
        for (const split of expense.splits) {
          if (split.user._id.toString() !== req.userId) {
            if (split.settled) {
              settled += split.amount;
            } else {
              youAreOwed += split.amount;
            }
          }
        }
      } else {
        // Someone else paid — check if I owe
        const mySplit = expense.splits.find(s => s.user._id.toString() === req.userId);
        if (mySplit) {
          if (mySplit.settled) {
            settled += mySplit.amount;
          } else {
            youOwe += mySplit.amount;
          }
        }
      }
    }

    res.json({
      youOwe: Math.round(youOwe * 100) / 100,
      youAreOwed: Math.round(youAreOwed * 100) / 100,
      settled: Math.round(settled * 100) / 100,
      totalBalance: Math.round((youAreOwed - youOwe) * 100) / 100,
    });
  } catch (err) {
    res.status(500).json({ message: "Failed to fetch balances" });
  }
}
