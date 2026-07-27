import express, { json } from "express";
import { connect, model, Schema } from "mongoose";

const app = express();        // ✅ PEHLE app banao
app.use(json());

// TEST ROOT API
app.get("/", (req, res) => {
  res.send("Backend is running 🚀");
});

// MongoDB connect
connect("mongodb://127.0.0.1:27017/crysense_db")
  .then(() => console.log("MongoDB Connected"))
  .catch(err => console.log(err));

// TEST API
app.get("/test", (req, res) => {
  res.send("API Working");
});

// USERS MODEL
const User = model(
  "User",
  new Schema({
    email: String,
    password: String
  }),
  "users"
);

// GET users
app.get("/users", async (req, res) => {
  const users = await User.find();
  res.json(users);
});

// POST user
app.post("/users", async (req, res) => {
  try {
    const user = new User({
      email: req.body.email,
      password: req.body.password
    });

    await user.save();
    res.status(201).json({ message: "User added successfully" });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

app.listen(3000, () => {
  console.log("Server running on port 3000");
});
