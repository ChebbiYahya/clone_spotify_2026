const router = require("express").Router();
const MusicController = require("../controllers/music.controller");
const upload = require("../middlewares/upload");

/**
 * @swagger
 * /music/storeMusic:
 *   post:
 *     summary: Create music with optional image and music file uploads
 *     tags: [Music]
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required: [userId, title, desc, artist]
 *             properties:
 *               userId:
 *                 type: string
 *                 example: 66f2dcdf8be4a0a90dd47b12
 *               title:
 *                 type: string
 *                 example: My Track
 *               desc:
 *                 type: string
 *                 example: A short description
 *               artist:
 *                 type: string
 *                 example: Burna Boy
 *               image:
 *                 type: string
 *                 format: binary
 *               musicURL:
 *                 type: string
 *                 format: binary
 *     responses:
 *       200:
 *         description: Music created
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: boolean
 *                 success:
 *                   $ref: '#/components/schemas/Music'
 */
router.post(
  "/storeMusic",
  upload.fields([
    { name: "image", maxCount: 1 },
    { name: "musicURL", maxCount: 1 },
  ]),
  MusicController.createMusic
);

/**
 * @swagger
 * /music/getUserMusicList/{userId}:
 *   get:
 *     summary: List music for one user
 *     tags: [Music]
 *     parameters:
 *       - in: path
 *         name: userId
 *         required: true
 *         schema:
 *           type: string
 *         example: 66f2dcdf8be4a0a90dd47b12
 *     responses:
 *       200:
 *         description: Music list returned
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: boolean
 *                 success:
 *                   type: array
 *                   items:
 *                     $ref: '#/components/schemas/Music'
 */
router.get("/getUserMusicList/:userId", MusicController.getUserMusic);

/**
 * @swagger
 * /music/deleteMusic/{id}:
 *   delete:
 *     summary: Delete one music by id
 *     tags: [Music]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *         example: 66f2ed408be4a0a90dd47b89
 *     responses:
 *       200:
 *         description: Music deleted
 *       404:
 *         description: Music not found
 */
router.delete("/deleteMusic/:id", MusicController.deleteMusic);

module.exports = router;
