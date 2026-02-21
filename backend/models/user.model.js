import { Schema, model } from 'mongoose';

const userSchema = new Schema({
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true,
    match: [
      /^\w+([.-]?\w+)*@\w+([.-]?\w+)*(\.\w{2,3})+$/,
      'Please fill a valid email address'
    ]
  },
  phoneNumber: {
    type: Number,
    sparse: true,
    unique: true,
  },
  fullname: {
    type: String,
    trim: true,
  },
  username: {
    type: String,
    required: true,
    unique: true,
    trim: true,
  },
  password: {
    type: String,
    required: true,
    trim: true,
    select: false,
  },
  profilePicture: {
    url: {
      type: String,
    },
    public_id: {
      type: String,
    }
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

const User = model('User', userSchema);
export default User;