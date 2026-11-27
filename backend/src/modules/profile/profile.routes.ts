import { Router } from "express";
import { eq } from "drizzle-orm";
import { z } from "zod";
import { db } from "../../db";
import { users, workerProfiles } from "../../db/schema";

const router = Router();

function safeUser(user: typeof users.$inferSelect) {
  const { passwordHash: _passwordHash, ...rest } = user;
  return rest;
}

router.get("/", async (_req, res) => {
  try {
    const user = res.locals.user as typeof users.$inferSelect;
    const [workerProfile] = user.role === "WORKER"
      ? await db.select().from(workerProfiles)
          .where(eq(workerProfiles.userId, user.id)).limit(1)
      : [];
    res.json({ user: safeUser(user), workerProfile: workerProfile ?? null });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Could not retrieve profile" });
  }
});

const schema = z.object({
  name: z.string().trim().min(2).max(100).optional(),
  location: z.string().trim().max(500).optional(),
  profession: z.string().trim().min(2).max(100).optional(),
  experience: z.number().int().min(0).max(60).optional(),
}).refine(v => Object.keys(v).length > 0, {
  message: "Provide at least one field to update",
});

router.patch("/", async (req, res) => {
  try {
    const user = res.locals.user as typeof users.$inferSelect;
    const parsed = schema.safeParse(req.body);
    if (!parsed.success) {
      res.status(400).json({ error: "Invalid profile details", details: parsed.error.issues });
      return;
    }
    const data = parsed.data;
    if (user.role !== "WORKER" &&
        (data.profession !== undefined || data.experience !== undefined)) {
      res.status(403).json({ error: "Only workers have professional profile fields" });
      return;
    }

    const result = await db.transaction(async tx => {
      const changes: { name?: string; location?: string | null; updatedAt: Date } = {
        updatedAt: new Date(),
      };
      if (data.name !== undefined) changes.name = data.name;
      if (data.location !== undefined) changes.location = data.location;
      const [updatedUser] = await tx.update(users).set(changes)
        .where(eq(users.id, user.id)).returning();

      let workerProfile: typeof workerProfiles.$inferSelect | null = null;
      if (user.role === "WORKER") {
        const [existing] = await tx.select().from(workerProfiles)
          .where(eq(workerProfiles.userId, user.id)).limit(1);
        if (existing) {
          const wc: { profession?: string; experience?: number } = {};
          if (data.profession !== undefined) wc.profession = data.profession;
          if (data.experience !== undefined) wc.experience = data.experience;
          if (Object.keys(wc).length) {
            [workerProfile] = await tx.update(workerProfiles).set(wc)
              .where(eq(workerProfiles.userId, user.id)).returning();
          } else workerProfile = existing;
        } else {
          [workerProfile] = await tx.insert(workerProfiles).values({
            userId: user.id,
            profession: data.profession ?? "Other",
            experience: data.experience ?? 0,
          }).returning();
        }
      }
      return { updatedUser, workerProfile };
    });

    res.json({ user: safeUser(result.updatedUser), workerProfile: result.workerProfile });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Could not update profile" });
  }
});

export default router;
