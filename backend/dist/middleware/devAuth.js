"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.devAuth = devAuth;
const drizzle_orm_1 = require("drizzle-orm");
const db_1 = require("../db");
const schema_1 = require("../db/schema");
async function devAuth(req, res, next) {
    try {
        const userId = req.header("x-demo-user-id");
        if (!userId) {
            res.status(401).json({
                error: "Missing demo user ID",
            });
            return;
        }
        const [user] = await db_1.db
            .select()
            .from(schema_1.users)
            .where((0, drizzle_orm_1.eq)(schema_1.users.id, userId))
            .limit(1);
        if (!user) {
            res.status(401).json({
                error: "Invalid user ID",
            });
            return;
        }
        res.locals.user = user;
        next();
    }
    catch (error) {
        console.error(error);
        res.status(500).json({
            error: "Authentication failed",
        });
    }
}
