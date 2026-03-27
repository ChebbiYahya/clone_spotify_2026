const fs = require("fs");
const path = require("path");
const MusicModel = require("../models/music.model");

class MusicServices {
  static async createMusic(userId, title, desc, artist, imageMeta, musicMeta) {
    const createMusic = new MusicModel({
      userId,
      title,
      desc,
      artist,
      image: imageMeta || undefined,
      music: musicMeta || undefined,
    });

    return await createMusic.save();
  }

  static async getMusicData(userId) {
    const musicData = await MusicModel.find({ userId }).sort({ createdAt: -1 });
    return musicData;
  }

  static async deleteMusic(id) {
    const doc = await MusicModel.findById(id);
    if (!doc) return null;

    for (const fileMeta of [doc.image, doc.music]) {
      if (!fileMeta?.filename) continue;
      const filePath = path.join(__dirname, "..", "public", "musics", fileMeta.filename);
      fs.promises.unlink(filePath).catch(() => {});
    }

    await MusicModel.deleteOne({ _id: id });
    return doc;
  }
}

module.exports = MusicServices;
