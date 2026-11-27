"use strict";
var __createBinding = (this && this.__createBinding) || (Object.create ? (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    var desc = Object.getOwnPropertyDescriptor(m, k);
    if (!desc || ("get" in desc ? !m.__esModule : desc.writable || desc.configurable)) {
      desc = { enumerable: true, get: function() { return m[k]; } };
    }
    Object.defineProperty(o, k2, desc);
}) : (function(o, m, k, k2) {
    if (k2 === undefined) k2 = k;
    o[k2] = m[k];
}));
var __setModuleDefault = (this && this.__setModuleDefault) || (Object.create ? (function(o, v) {
    Object.defineProperty(o, "default", { enumerable: true, value: v });
}) : function(o, v) {
    o["default"] = v;
});
var __importStar = (this && this.__importStar) || (function () {
    var ownKeys = function(o) {
        ownKeys = Object.getOwnPropertyNames || function (o) {
            var ar = [];
            for (var k in o) if (Object.prototype.hasOwnProperty.call(o, k)) ar[ar.length] = k;
            return ar;
        };
        return ownKeys(o);
    };
    return function (mod) {
        if (mod && mod.__esModule) return mod;
        var result = {};
        if (mod != null) for (var k = ownKeys(mod), i = 0; i < k.length; i++) if (k[i] !== "default") __createBinding(result, mod, k[i]);
        __setModuleDefault(result, mod);
        return result;
    };
})();
Object.defineProperty(exports, "__esModule", { value: true });
const auth_1 = require("../../middleware/auth");
const express_1 = require("express");
const drizzle_orm_1 = require("drizzle-orm");
const zod_1 = require("zod");
const bcryptjs_1 = require("bcryptjs");
const jwt = __importStar(require("jsonwebtoken"));
const db_1 = require("../../db");
const schema_1 = require("../../db/schema");
const router = (0, express_1.Router)();
const SALT_ROUNDS = 12;
function issueToken(userId) {
    const secret = process.env.JWT_SECRET;
    if (!secret)
        throw new Error("JWT_SECRET is not configured");
    return jwt.sign({}, secret, { subject: userId, expiresIn: "7d" });
}
function publicUser(user) {
    const { passwordHash: _passwordHash, ...safeUser } = user;
    return safeUser;
}
const registerSchema = zod_1.z.object({
    name: zod_1.z.string().trim().min(2).max(100),
    phoneNumber: zod_1.z.string().trim().regex(/^\+[1-9]\d{7,14}$/, "Use an international phone number, e.g. +919876543210"),
    password: zod_1.z.string().min(8).max(72),
    role: zod_1.z.enum(["CLIENT", "WORKER"]),
    location: zod_1.z.string().trim().max(500).optional(),
    profession: zod_1.z.string().trim().min(2).max(100).optional(),
    experience: zod_1.z.number().int().min(0).max(60).optional(),
});
router.post("/register", async (req, res) => {
    const parsed = registerSchema.safeParse(req.body);
    if (!parsed.success) {
        res.status(400).json({ error: "Invalid registration details", details: parsed.error.issues });
        return;
    }
    try {
        const data = parsed.data;
        const passwordHash = await (0, bcryptjs_1.hash)(data.password, SALT_ROUNDS);
        const user = await db_1.db.transaction(async (tx) => {
            const [created] = await tx.insert(schema_1.users).values({
                name: data.name,
                phoneNumber: data.phoneNumber,
                passwordHash,
                role: data.role,
                location: data.location,
            }).returning();
            if (data.role === "WORKER") {
                await tx.insert(schema_1.workerProfiles).values({
                    userId: created.id,
                    profession: data.profession ?? "Other",
                    experience: data.experience ?? 0,
                });
            }
            return created;
        });
        res.status(201).json({ user: publicUser(user), token: issueToken(user.id) });
    }
    catch (error) {
        if (error?.code === "23505") {
            res.status(409).json({ error: "An account with this phone number already exists" });
            return;
        }
        console.error(error);
        res.status(500).json({ error: "Could not register account" });
    }
});
const loginSchema = zod_1.z.object({
    phoneNumber: zod_1.z.string().trim().regex(/^\+[1-9]\d{7,14}$/),
    password: zod_1.z.string().min(1).max(72),
});
router.post("/login", async (req, res) => {
    const parsed = loginSchema.safeParse(req.body);
    if (!parsed.success) {
        res.status(400).json({ error: "Enter a valid phone number and password" });
        return;
    }
    try {
        const [user] = await db_1.db.select().from(schema_1.users)
            .where((0, drizzle_orm_1.eq)(schema_1.users.phoneNumber, parsed.data.phoneNumber)).limit(1);
        if (!user?.passwordHash || !(await (0, bcryptjs_1.compare)(parsed.data.password, user.passwordHash))) {
            res.status(401).json({ error: "Invalid phone number or password" });
            return;
        }
        res.json({ user: publicUser(user), token: issueToken(user.id) });
    }
    catch (error) {
        console.error(error);
        res.status(500).json({ error: "Could not log in" });
    }
});
router.get("/me", auth_1.authenticate, (req, res) => {
    const user = res.locals.user;
    const { passwordHash, ...safeUser } = user;
    res.json({ user: safeUser });
});
exports.default = router;
