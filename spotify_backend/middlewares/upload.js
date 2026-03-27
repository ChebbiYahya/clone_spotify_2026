const multer = require("multer");
const path = require("path");
const fs = require("fs");

const uploadDir = path.join(__dirname, "..", "public", "musics");
fs.mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const ext = path.extname(file.originalname);
    const base = path.basename(file.originalname, ext).replace(/\s+/g, "_");
    cb(null, Date.now() + "-" + base + ext);
  },
});

const fileFilter = (req, file, cb) => {
  const isImageField = file.fieldname === "image" && file.mimetype.startsWith("image/");
  const isMusicField =
    file.fieldname === "musicURL" &&
    (file.mimetype.startsWith("audio/") || file.mimetype === "application/octet-stream");

  if (!isImageField && !isMusicField) {
    return cb(new Error("Formats de fichiers non autorises pour image ou musicURL"));
  }

  cb(null, true);
};

module.exports = multer({
  storage,
  fileFilter,
  limits: { fileSize: 20 * 1024 * 1024 },
});
