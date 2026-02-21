import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import User from "../models/user.model.js";

export async function register(req, res) {
  try {
    const { email, username, password, fullname, phoneNumber } = req.body;

    const hashedPassword = await bcrypt.hash(password, 10);
    const user = new User({ email, username, password: hashedPassword, fullname, phoneNumber });
    await user.save();

    const token = jwt.sign({ id: user._id }, process.env.JWT_SECRET, { expiresIn: "7d" });
    const userData = await User.findById(user._id).select('-password');

    return res.status(201).json({ message: "User registered successfully", userData, token });
  } catch (err) {
    if (err.code === 11000) {
      const duplicatedField = Object.keys(err.keyPattern)[0];
      return res.status(400).json({ message: `${duplicatedField} already exists` });
    }

    if (err.name === 'ValidationError') {
      const firstError = Object.values(err.errors)[0];
      return res.status(400).json({ message: firstError.message });
    }

    return res.status(500).json({ message: "Internal Server Error" });
  }
}

export async function login(req, res) {
  try {
    const { identifier, password } = req.body;

    const userCreds = await User.findOne({
      $or: [{ email: identifier }, { username: identifier }]
    }).select('+password');

    if (!userCreds) return res.status(404).json({ message: "User not found" });

    const isMatch = await bcrypt.compare(password, userCreds.password);
    if (!isMatch) return res.status(403).json({ message: "Invalid credentials" });

    const token = jwt.sign({ id: userCreds._id }, process.env.JWT_SECRET, { expiresIn: "7d" });

    const userData = await User.findById(userCreds._id).select('-password');

    res.json({ message: "Login successful", userData, token });
  } catch (e) {
    return res.status(500).json({ message: "Internal Server Error" });
  }
}
