"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.users = void 0;
const pg_core_1 = require("drizzle-orm/pg-core");
const enums_1 = require("./enums");
exports.users = (0, pg_core_1.pgTable)("users", {
    id: (0, pg_core_1.uuid)("id").defaultRandom().primaryKey(),
    phoneNumber: (0, pg_core_1.varchar)("phone_number", { length: 16 }).notNull().unique(),
    name: (0, pg_core_1.varchar)("name", { length: 100 }).notNull(),
    passwordHash: (0, pg_core_1.varchar)("password_hash", { length: 255 }),
    role: (0, enums_1.userRoleEnum)("role").notNull(),
    location: (0, pg_core_1.text)("location"),
    rating: (0, pg_core_1.doublePrecision)("rating"),
    createdAt: (0, pg_core_1.timestamp)("created_at", { withTimezone: true }).defaultNow().notNull(),
    updatedAt: (0, pg_core_1.timestamp)("updated_at", { withTimezone: true }).defaultNow().notNull(),
});
