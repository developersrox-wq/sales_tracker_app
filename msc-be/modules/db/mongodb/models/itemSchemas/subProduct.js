import mongoose from "mongoose";
import { imageSchema } from "./imageSchema.js";

export const SubProductSchema = new mongoose.Schema({
    displayName: String, 
    _id : { type : Number },
    price: Number,
    profit : { type : Number, default: 0 },
    image : imageSchema
});

export const SubProduct = mongoose.model("subTypes", SubProductSchema);