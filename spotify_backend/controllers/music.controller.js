const MusicService = require("../services/music.service");

exports.createMusic = async (req, res, next) => {
  try {
    const { userId, title, desc, artist } = req.body;
    const imageFile = req.files?.image?.[0];
    const musicFile = req.files?.musicURL?.[0];

    let imageMeta;
    if (imageFile) {
      imageMeta = {
        filename: imageFile.filename,
        mimetype: imageFile.mimetype,
        size: imageFile.size,
        url: `/musics/${imageFile.filename}`,
      };
    }

    let musicMeta;
    if (musicFile) {
      musicMeta = {
        filename: musicFile.filename,
        mimetype: musicFile.mimetype,
        size: musicFile.size,
        url: `/musics/${musicFile.filename}`,
      };
    }

    const music = await MusicService.createMusic(userId, title, desc, artist, imageMeta, musicMeta);
    res.json({ status: true, success: music });
  } catch (error) {
    next(error);
  }
};

exports.getUserMusic = async (req, res, next) => {
  try {
    const { userId } = req.params;
    const musics = await MusicService.getMusicData(userId);
    res.json({ status: true, success: musics });
  } catch (error) {
    next(error);
  }
};

exports.deleteMusic = async (req, res, next) => {
  try {
    const { id } = req.params;
    const deleted = await MusicService.deleteMusic(id);
    if (!deleted) return res.status(404).json({ status: false, error: "Introuvable" });
    res.json({ status: true, success: deleted });
  } catch (error) {
    next(error);
  }
};
