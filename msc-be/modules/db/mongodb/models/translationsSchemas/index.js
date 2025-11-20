import mongoose from "mongoose";

export const translationSchema = mongoose.Schema({
    _id : String,
    data : {
        type : Map,
        of : { type : Map, of : String },
        default : {}
    }
}, {
    collection : 'translations'
});

export const Translation = mongoose.model('translation', translationSchema);