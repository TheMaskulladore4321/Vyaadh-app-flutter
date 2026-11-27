
import { pgEnum } from "drizzle-orm/pg-core";

export const userRoleEnum = pgEnum("user_role", [
  "CLIENT",
  "WORKER",
]);

export const taskStatusEnum = pgEnum("task_status", [
  "OPEN",
  "ALLOTTED",
  "DONE",
]);
