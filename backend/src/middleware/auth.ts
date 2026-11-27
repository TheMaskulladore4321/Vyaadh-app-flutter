import { Request, Response, NextFunction } from "express";
import { eq } from "drizzle-orm";
import * as jwt from "jsonwebtoken";

import { db } from "../db";
import { users } from "../db/schema";

export async function authenticate(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  try {
    const header = req.header("authorization");
    const token = header?.startsWith("Bearer ") ? header.slice(7) : null;

    if (!token) {
      res.status(401).json({ error: "Authentication required" });
      return;
    }

    const secret = process.env.JWT_SECRET;
    if (!secret) throw new Error("JWT_SECRET is not configured");

    const decoded = jwt.verify(token, secret);
    if (typeof decoded === "string" || !decoded.sub) {
      res.status(401).json({ error: "Invalid session" });
      return;
    }

    const [user] = await db.select().from(users)
      .where(eq(users.id, decoded.sub)).limit(1);

    if (!user) {
      res.status(401).json({ error: "Account not found" });
      return;
    }

    res.locals.user = user;
    next();
  } catch (error) {
    if (error instanceof jwt.JsonWebTokenError || error instanceof jwt.TokenExpiredError) {
      res.status(401).json({ error: "Session is invalid or has expired. Please log in again." });
      return;
    }
    console.error(error);
    res.status(500).json({ error: "Authentication failed" });
  }
}
