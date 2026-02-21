import { Router } from 'express';
import { authenticate } from '../middleware/auth.middleware.js';
import {
  createExpense,
  getExpenses,
  getExpenseById,
  updateExpense,
  deleteExpense,
  settleExpense,
  getAnalytics,
} from '../controllers/expense.controller.js';

const router = Router();

router.use(authenticate);

router.post('/', createExpense);
router.get('/', getExpenses);
router.get('/analytics', getAnalytics);
router.get('/:id', getExpenseById);
router.put('/:id', updateExpense);
router.delete('/:id', deleteExpense);
router.post('/:id/settle', settleExpense);

export default router;
