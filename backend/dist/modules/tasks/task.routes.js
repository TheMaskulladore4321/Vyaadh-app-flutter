"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const drizzle_orm_1 = require("drizzle-orm");
const zod_1 = require("zod");
const db_1 = require("../../db");
const schema_1 = require("../../db/schema");
const router = (0, express_1.Router)();
// GET /api/tasks
// List open tasks. Workers only.
router.get("/", async (req, res) => {
    try {
        const user = res.locals.user;
        if (user.role !== "WORKER") {
            res.status(403).json({ error: "Workers only" });
            return;
        }
        const profession = typeof req.query.profession === "string"
            ? req.query.profession
            : undefined;
        const conditions = profession
            ? (0, drizzle_orm_1.and)((0, drizzle_orm_1.eq)(schema_1.tasks.status, "OPEN"), (0, drizzle_orm_1.eq)(schema_1.tasks.profession, profession))
            : (0, drizzle_orm_1.eq)(schema_1.tasks.status, "OPEN");
        const result = await db_1.db
            .select()
            .from(schema_1.tasks)
            .where(conditions)
            .orderBy((0, drizzle_orm_1.desc)(schema_1.tasks.createdAt));
        res.json(result);
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not retrieve tasks" });
    }
});
// GET /api/tasks/mine
// Get tasks associated with the current user.
router.get("/mine", async (req, res) => {
    try {
        const user = res.locals.user;
        const result = await db_1.db
            .select()
            .from(schema_1.tasks)
            .where((0, drizzle_orm_1.or)((0, drizzle_orm_1.eq)(schema_1.tasks.clientId, user.id), (0, drizzle_orm_1.eq)(schema_1.tasks.workerId, user.id)))
            .orderBy((0, drizzle_orm_1.desc)(schema_1.tasks.createdAt));
        res.json(result);
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not retrieve your tasks" });
    }
});
// GET /api/tasks/:id
// Retrieve one task.
router.get("/:id", async (req, res) => {
    try {
        const [task] = await db_1.db
            .select()
            .from(schema_1.tasks)
            .where((0, drizzle_orm_1.eq)(schema_1.tasks.id, req.params.id))
            .limit(1);
        if (!task) {
            res.status(404).json({ error: "Task not found" });
            return;
        }
        res.json(task);
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not retrieve task" });
    }
});
// POST /api/tasks
// Create a task. Clients only.
router.post("/", async (req, res) => {
    try {
        const user = res.locals.user;
        if (user.role !== "CLIENT") {
            res.status(403).json({ error: "Clients only" });
            return;
        }
        const schema = zod_1.z.object({
            dateTime: zod_1.z.coerce.date(),
            durationHours: zod_1.z.number(),
            location: zod_1.z.string(),
            description: zod_1.z.string(),
            profession: zod_1.z.string(),
        });
        const parsed = schema.safeParse(req.body);
        if (!parsed.success) {
            res.status(400).json({
                error: "Invalid task data",
                details: parsed.error.issues,
            });
            return;
        }
        const [task] = await db_1.db
            .insert(schema_1.tasks)
            .values({
            ...parsed.data,
            clientId: user.id,
        })
            .returning();
        res.status(201).json(task);
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not create task" });
    }
});
// PATCH /api/tasks/:id/accept
// Accept an open task. Workers only.
router.patch("/:id/accept", async (req, res) => {
    try {
        const user = res.locals.user;
        if (user.role !== "WORKER") {
            res.status(403).json({ error: "Workers only" });
            return;
        }
        const [task] = await db_1.db
            .update(schema_1.tasks)
            .set({
            workerId: user.id,
            status: "ALLOTTED",
            updatedAt: new Date(),
        })
            .where((0, drizzle_orm_1.and)((0, drizzle_orm_1.eq)(schema_1.tasks.id, req.params.id), (0, drizzle_orm_1.eq)(schema_1.tasks.status, "OPEN")))
            .returning();
        if (!task) {
            res.status(409).json({
                error: "Task is unavailable or already accepted",
            });
            return;
        }
        res.json(task);
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not accept task" });
    }
});
// PATCH /api/tasks/:id/complete
// Complete an accepted task. Assigned worker only.
router.patch("/:id/complete", async (req, res) => {
    try {
        const user = res.locals.user;
        if (user.role !== "WORKER") {
            res.status(403).json({ error: "Workers only" });
            return;
        }
        const [task] = await db_1.db
            .update(schema_1.tasks)
            .set({
            status: "DONE",
            updatedAt: new Date(),
        })
            .where((0, drizzle_orm_1.and)((0, drizzle_orm_1.eq)(schema_1.tasks.id, req.params.id), (0, drizzle_orm_1.eq)(schema_1.tasks.workerId, user.id), (0, drizzle_orm_1.eq)(schema_1.tasks.status, "ALLOTTED")))
            .returning();
        if (!task) {
            res.status(409).json({
                error: "Task is not assigned to you or cannot be completed",
            });
            return;
        }
        res.json(task);
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not complete task" });
    }
});
exports.default = router;
