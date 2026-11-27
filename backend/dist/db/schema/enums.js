"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.taskStatusEnum = exports.userRoleEnum = void 0;
const pg_core_1 = require("drizzle-orm/pg-core");
exports.userRoleEnum = (0, pg_core_1.pgEnum)("user_role", [
    "CLIENT",
    "WORKER",
]);
exports.taskStatusEnum = (0, pg_core_1.pgEnum)("task_status", [
    "OPEN",
    "ALLOTTED",
    "DONE",
]);
