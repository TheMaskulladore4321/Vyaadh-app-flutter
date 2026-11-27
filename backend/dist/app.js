"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = __importDefault(require("express"));
const cors_1 = __importDefault(require("cors"));
const helmet_1 = __importDefault(require("helmet"));
const drizzle_orm_1 = require("drizzle-orm");
const db_1 = require("./db");
const auth_routes_1 = __importDefault(require("./modules/auth/auth.routes"));
const task_routes_1 = __importDefault(require("./modules/tasks/task.routes"));
const auth_1 = require("./middleware/auth");
const app = (0, express_1.default)();
app.use((0, helmet_1.default)());
app.use((0, cors_1.default)());
app.use(express_1.default.json());
app.get("/api/health", (_req, res) => {
    res.json({ status: "ok", message: "Vyaadh API is running" });
});
app.get("/api/health/db", async (_req, res) => {
    try {
        await db_1.db.execute((0, drizzle_orm_1.sql) `SELECT 1`);
        res.json({ status: "ok", database: "connected" });
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ status: "error", database: "disconnected" });
    }
});
app.use("/api/auth", auth_routes_1.default);
app.use("/api/tasks", auth_1.authenticate, task_routes_1.default);
exports.default = app;
