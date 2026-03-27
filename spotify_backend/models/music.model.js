const mongoose = require("mongoose");
const { Schema } = mongoose;
const UserModel = require("../models/user.model");

const fileSchema = new Schema(
  {
    filename: String,
    mimetype: String,
    size: Number,
    url: String,
  },
  { _id: false }
);

const musicSchema = new Schema(
  {
    userId: {
      type: Schema.Types.ObjectId,
      ref: UserModel.modelName,
      required: true,
    },
    title: { type: String, required: true },
    desc: { type: String, required: true },
    artist: { type: String, default: "" },
    image: fileSchema,
    music: fileSchema,
  },
  {
    timestamps: true,
    versionKey: "__v",
    toJSON: { virtuals: false },
    toObject: { virtuals: false },
  }
);

musicSchema.set("toJSON", {
  transform: (doc, ret) => {
    ret.imageURL = ret.image?.url || null;
    ret.musicURL = ret.music?.url || null;
    delete ret.image;
    delete ret.music;
    return ret;
  },
});

const MusicModel = mongoose.model("music", musicSchema);
module.exports = MusicModel;
