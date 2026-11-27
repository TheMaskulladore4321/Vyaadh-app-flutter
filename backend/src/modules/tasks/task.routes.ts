
import { Router } from "express";
import {
  and,
  desc,
  eq,
  or,
} from "drizzle-orm";
import { z } from "zod";

import { db } from "../../db";
import { tasks } from "../../db/schema";

const router = Router();

// GET /api/tasks
// List open tasks. Workers only.
router.get("/", async (req, res) => {
  try {
    const user = res.locals.user;

    if (user.role !== "WORKER") {
      res.status(403).json({ error: "Workers only" });
      return;
    }

    const profession =
      typeof req.query.profession === "string"
        ? req.query.profession
        : undefined;

    const conditions = profession
      ? and(
          eq(tasks.status, "OPEN"),
          eq(tasks.profession, profession)
        )
      : eq(tasks.status, "OPEN");

    const result = await db
      .select()
      .from(tasks)
      .where(conditions)
      .orderBy(desc(tasks.createdAt));

    res.json(result);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Could not retrieve tasks" });
  }
});

// GET /api/tasks/mine
// Get tasks associated with the current user.
router.get("/mine", async (req, res) => {
  try {
    const user = res.locals.user;

    const result = await db
      .select()
      .from(tasks)
      .where(
        or(
          eq(tasks.clientId, user.id),
          eq(tasks.workerId, user.id)
        )
      )
      .orderBy(desc(tasks.createdAt));

    res.json(result);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Could not retrieve your tasks" });
  }
});

// GET /api/tasks/:id
// Retrieve one task.
router.get("/:id", async (req, res) => {
  try {
    const [task] = await db
      .select()
      .from(tasks)
      .where(eq(tasks.id, req.params.id))
      .limit(1);

    if (!task) {
      res.status(404).json({ error: "Task not found" });
      return;
    }

    res.json(task);
  } catch (error) {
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

    const schema = z.object({
      dateTime: z.coerce.date(),
      durationHours: z.number(),
      location: z.string(),
      description: z.string(),
      profession: z.string(),
    });

    const parsed = schema.safeParse(req.body);

    if (!parsed.success) {
      res.status(400).json({
        error: "Invalid task data",
        details: parsed.error.issues,
      });
      return;
    }

    const [task] = await db
      .insert(tasks)
      .values({
        ...parsed.data,
        clientId: user.id,
      })
      .returning();

    res.status(201).json(task);
  } catch (error) {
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

    const [task] = await db
      .update(tasks)
      .set({
        workerId: user.id,
        status: "ALLOTTED",
        updatedAt: new Date(),
      })
      .where(
        and(
          eq(tasks.id, req.params.id),
          eq(tasks.status, "OPEN")
        )
      )
      .returning();

    if (!task) {
      res.status(409).json({
        error: "Task is unavailable or already accepted",
      });
      return;
    }

    res.json(task);
  } catch (error) {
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

    const [task] = await db
      .update(tasks)
      .set({
        status: "DONE",
        updatedAt: new Date(),
      })
      .where(
        and(
          eq(tasks.id, req.params.id),
          eq(tasks.workerId, user.id),
          eq(tasks.status, "ALLOTTED")
        )
      )
      .returning();

    if (!task) {
      res.status(409).json({
        error: "Task is not assigned to you or cannot be completed",
      });
      return;
    }

    res.json(task);
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Could not complete task" });
  }
});

export default router;
