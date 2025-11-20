import { Router } from "express";
import { getCategories } from "./routes/items/category.js";
import locale from "./routes/items/locale.js";

export const Routes = Router();

Routes.post('/v1/category', getCategories);
Routes.post('/v1/locale', locale);