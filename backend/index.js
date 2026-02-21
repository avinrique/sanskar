// Initialization
import app from './app.js';
import mongoose from 'mongoose';

// Routes
app.get('/', (_req, res) => {
    res.send("Splitwise backend.");
});

mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log("Connected to MongoDB!"))
  .catch((err) => console.error("MongoDB connection error:", err.message));

// Starting the server in a port
app.listen(process.env.PORT, () => {
    console.log(`Server Started at PORT: ${process.env.PORT}`);
});