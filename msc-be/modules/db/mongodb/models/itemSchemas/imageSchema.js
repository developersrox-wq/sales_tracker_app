import mongoose from "mongoose";

export const imageSchema = new mongoose.Schema({
    name : String,
    hash : String
});

export const Image = mongoose.model("image", imageSchema);

