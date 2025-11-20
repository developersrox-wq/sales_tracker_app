import mongoose from "mongoose";
import { SubProductSchema } from "./subProduct.js";
import { imageSchema } from "./imageSchema.js";

export const ProductSchema = new mongoose.Schema({
  _id : { type : Number },
  name: { type: String, required: true },
  price: { type: Number, default: null },
  profit: { type: Number, default: null },
  image : { type : imageSchema, default: null },
  selectedSubItemId: { type: Number, default: null },
  subTypes: { type: [SubProductSchema], default: [] }
});

export const Product = mongoose.model("products", ProductSchema);