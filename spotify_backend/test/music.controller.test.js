const test = require("node:test");
const assert = require("node:assert/strict");

const MusicController = require("../controllers/music.controller");
const MusicService = require("../services/music.service");

test("createMusic construit image et musicURL a partir des fichiers multipart", async () => {
  const originalCreateMusic = MusicService.createMusic;
  const capturedArgs = [];

  MusicService.createMusic = async (...args) => {
    capturedArgs.push(args);
    return {
      _id: "music-1",
      title: args[1],
      imageURL: args[3]?.url ?? null,
      musicURL: args[4]?.url ?? null,
    };
  };

  const req = {
    body: { userId: "user-1", title: "Track", desc: "Description" },
    files: {
      image: [{ filename: "cover.png", mimetype: "image/png", size: 1234 }],
      musicURL: [{ filename: "song.mp3", mimetype: "audio/mpeg", size: 5678 }],
    },
  };

  let jsonPayload;
  const res = {
    json(payload) {
      jsonPayload = payload;
    },
  };

  let nextError;
  const next = (error) => {
    nextError = error;
  };

  try {
    await MusicController.createMusic(req, res, next);

    assert.equal(nextError, undefined);
    assert.deepEqual(capturedArgs[0], [
      "user-1",
      "Track",
      "Description",
      {
        filename: "cover.png",
        mimetype: "image/png",
        size: 1234,
        url: "/musics/cover.png",
      },
      {
        filename: "song.mp3",
        mimetype: "audio/mpeg",
        size: 5678,
        url: "/musics/song.mp3",
      },
    ]);
    assert.deepEqual(jsonPayload, {
      status: true,
      success: {
        _id: "music-1",
        title: "Track",
        imageURL: "/musics/cover.png",
        musicURL: "/musics/song.mp3",
      },
    });
  } finally {
    MusicService.createMusic = originalCreateMusic;
  }
});

test("getUserMusic renvoie la liste du service telle quelle", async () => {
  const originalGetMusicData = MusicService.getMusicData;
  const expected = [{ _id: "music-1", imageURL: "/musics/cover.png", musicURL: "/musics/song.mp3" }];

  MusicService.getMusicData = async (userId) => {
    assert.equal(userId, "user-1");
    return expected;
  };

  const req = { params: { userId: "user-1" } };
  let jsonPayload;
  const res = {
    json(payload) {
      jsonPayload = payload;
    },
  };

  try {
    await MusicController.getUserMusic(req, res, () => {});
    assert.deepEqual(jsonPayload, { status: true, success: expected });
  } finally {
    MusicService.getMusicData = originalGetMusicData;
  }
});
