import { authenticate } from "../../middleware/auth";
import { Router } from "express";
import { eq } from "drizzle-orm";
import { z } from "zod";
import { hash, compare } from "bcryptjs";
import * as jwt from "jsonwebtoken";

import { db } from "../../db";
import { users, workerProfiles } from "../../db/schema";

const router = Router();
const SALT_ROUNDS = 12;

function issueToken(userId: string) {
  const secret = process.env.JWT_SECRET;
  if (!secret) throw new Error("JWT_SECRET is not configured");
  return jwt.sign({}, secret, { subject: userId, expiresIn: "7d" });
}

function publicUser(user: typeof users.$inferSelect) {
  const { passwordHash: _passwordHash, ...safeUser } = user;
  return safeUser;
}

const registerSchema = z.object({
  name: z.string().trim().min(2).max(100),
  phoneNumber: z.string().trim().regex(/^\+[1-9]\d{7,14}$/, "Use an international phone number, e.g. +919876543210"),
  password: z.string().min(8).max(72),
  role: z.enum(["CLIENT", "WORKER"]),
  location: z.string().trim().max(500).optional(),
  profession: z.string().trim().min(2).max(100).optional(),
  experience: z.number().int().min(0).max(60).optional(),
});

router.post("/register", async (req, res) => {
  const parsed = registerSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: "Invalid registration details", details: parsed.error.issues });
    return;
  }

  try {
    const data = parsed.data;
    const passwordHash = await hash(data.password, SALT_ROUNDS);

    const user = await db.transaction(async (tx) => {
      const [created] = await tx.insert(users).values({
        name: data.name,
        phoneNumber: data.phoneNumber,
        passwordHash,
        role: data.role,
        location: data.location,
      }).returning();

      if (data.role === "WORKER") {
        await tx.insert(workerProfiles).values({
          userId: created.id,
          profession: data.profession ?? "Other",
          experience: data.experience ?? 0,
        });
      }
      return created;
    });

    res.status(201).json({ user: publicUser(user), token: issueToken(user.id) });
  } catch (error: any) {
    if (error?.code === "23505") {
      res.status(409).json({ error: "An account with this phone number already exists" });
      return;
    }
    console.error(error);
    res.status(500).json({ error: "Could not register account" });
  }
});

const loginSchema = z.object({
  phoneNumber: z.string().trim().regex(/^\+[1-9]\d{7,14}$/),
  password: z.string().min(1).max(72),
});

router.post("/login", async (req, res) => {
  const parsed = loginSchema.safeParse(req.body);
  if (!parsed.success) {
    res.status(400).json({ error: "Enter a valid phone number and password" });
    return;
  }

  try {
    const [user] = await db.select().from(users)
      .where(eq(users.phoneNumber, parsed.data.phoneNumber)).limit(1);

    if (!user?.passwordHash || !(await compare(parsed.data.password, user.passwordHash))) {
      res.status(401).json({ error: "Invalid phone number or password" });
      return;
    }

    res.json({ user: publicUser(user), token: issueToken(user.id) });
  } catch (error) {
    console.error(error);
    res.status(500).json({ error: "Could not log in" });
  }
});

router.get("/me", authenticate, (req, res) => {
     const user = res.locals.user;
     const { passwordHash, ...safeUser } = user;
     res.json({ user: safeUser });
   });

export default router;
