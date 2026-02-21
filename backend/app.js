import express from 'express';
import authRoutes from './routes/auth.route.js';
import groupRoutes from './routes/group.route.js';
import expenseRoutes from './routes/expense.route.js';
import userRoutes from './routes/user.route.js';
import dotenv from 'dotenv';
import cors from 'cors';

const app = express();

app.use(cors());

dotenv.config();

// Helps read json data
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/groups', groupRoutes);
app.use('/api/expenses', expenseRoutes);
app.use('/api/user', userRoutes);

export default app;
