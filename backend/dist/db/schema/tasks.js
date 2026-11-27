"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.tasks = void 0;
const pg_core_1 = require("drizzle-orm/pg-core");
const users_1 = require("./users");
const enums_1 = require("./enums");
exports.tasks = (0, pg_core_1.pgTable)("tasks", {
    id: (0, pg_core_1.uuid)("id").defaultRandom().primaryKey(),
    clientId: (0, pg_core_1.uuid)("client_id")
        .notNull()
        .references(() => users_1.users.id),
    workerId: (0, pg_core_1.uuid)("worker_id")
        .references(() => users_1.users.id),
    dateTime: (0, pg_core_1.timestamp)("date_time", {
        withTimezone: true,
    }).notNull(),
    durationHours: (0, pg_core_1.doublePrecision)("duration_hours").notNull(),
    location: (0, pg_core_1.text)("location").notNull(),
    description: (0, pg_core_1.text)("description").notNull(),
    profession: (0, pg_core_1.varchar)("profession", {
        length: 100,
    }).notNull(),
    status: (0, enums_1.taskStatusEnum)("status")
        .default("OPEN")
        .notNull(),
    createdAt: (0, pg_core_1.timestamp)("created_at", {
        withTimezone: true,
    }).defaultNow().notNull(),
    updatedAt: (0, pg_core_1.timestamp)("updated_at", {
        withTimezone: true,
    }).defaultNow().notNull(),
}, (table) => [
    (0, pg_core_1.index)("tasks_status_idx").on(table.status),
    (0, pg_core_1.index)("tasks_profession_idx").on(table.profession),
    (0, pg_core_1.index)("tasks_date_time_idx").on(table.dateTime),
    (0, pg_core_1.index)("tasks_client_id_idx").on(table.clientId),
    (0, pg_core_1.index)("tasks_worker_id_idx").on(table.workerId),
]);
