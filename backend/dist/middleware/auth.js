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
exports.authenticate = authenticate;
const drizzle_orm_1 = require("drizzle-orm");
const jwt = __importStar(require("jsonwebtoken"));
const db_1 = require("../db");
const schema_1 = require("../db/schema");
async function authenticate(req, res, next) {
    try {
        const header = req.header("authorization");
        const token = header?.startsWith("Bearer ") ? header.slice(7) : null;
        if (!token) {
            res.status(401).json({ error: "Authentication required" });
            return;
        }
        const secret = process.env.JWT_SECRET;
        if (!secret)
            throw new Error("JWT_SECRET is not configured");
        const decoded = jwt.verify(token, secret);
        if (typeof decoded === "string" || !decoded.sub) {
            res.status(401).json({ error: "Invalid session" });
            return;
        }
        const [user] = await db_1.db.select().from(schema_1.users)
            .where((0, drizzle_orm_1.eq)(schema_1.users.id, decoded.sub)).limit(1);
        if (!user) {
            res.status(401).json({ error: "Account not found" });
            return;
        }
        res.locals.user = user;
        next();
    }
    catch (error) {
        if (error instanceof jwt.JsonWebTokenError || error instanceof jwt.TokenExpiredError) {
            res.status(401).json({ error: "Session is invalid or has expired. Please log in again." });
            return;
        }
        console.error(error);
        res.status(500).json({ error: "Authentication failed" });
    }
}
