
import { Request, Response, NextFunction } from "express";
import { eq } from "drizzle-orm";

import { db } from "../db";
import { users } from "../db/schema";

export async function devAuth(
  req: Request,
  res: Response,
  next: NextFunction
) {
  try {
    const userId = req.header("x-demo-user-id");

    if (!userId) {
      res.status(401).json({
        error: "Missing demo user ID",
      });
      return;
    }

    const [user] = await db
      .select()
      .from(users)
      .where(eq(users.id, userId))
      .limit(1);

    if (!user) {
      res.status(401).json({
        error: "Invalid user ID",
      });
      return;
    }

    res.locals.user = user;
    next();
  } catch (error) {
    console.error(error);
    res.status(500).json({
      error: "Authentication failed",
    });
  }
}
