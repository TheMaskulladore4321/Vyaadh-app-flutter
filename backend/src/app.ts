import express from "express";
import cors from "cors";
import helmet from "helmet";
import { sql } from "drizzle-orm";
import profileRoutes from "./modules/profile/profile.routes";
import { authenticate } from "./middleware/auth";
import { db } from "./db";
import authRoutes from "./modules/auth/auth.routes";
import taskRoutes from "./modules/tasks/task.routes";

const app = express();

app.use(helmet());
app.use(cors());
app.use(express.json());

app.get("/api/health", (_req, res) => {
  res.json({ status: "ok", message: "Vyaadh API is running" });
});

app.get("/api/health/db", async (_req, res) => {
  try {
    await db.execute(sql`SELECT 1`);
    res.json({ status: "ok", database: "connected" });
  } catch (error) {
    console.error(error);
    res.status(500).json({ status: "error", database: "disconnected" });
  }
});

app.use("/api/auth", authRoutes);
app.use("/api/tasks", authenticate, taskRoutes);
app.use("/api/profile", authenticate, profileRoutes);

export default app;
