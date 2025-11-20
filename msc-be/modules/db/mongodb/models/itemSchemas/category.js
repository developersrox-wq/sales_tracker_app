import mongoose from "mongoose";
import { ProductSchema } from "./product.js";

export const CategorySchema = new mongoose.Schema({
    _id : { type : Number },    
    name : String,
    mode : Number,
    products : [ProductSchema]
}, {
    collection: "category"
});

export const Category = mongoose.model("category", CategorySchema);