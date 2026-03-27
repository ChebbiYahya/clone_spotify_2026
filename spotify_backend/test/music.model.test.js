const test = require("node:test");
const assert = require("node:assert/strict");

const MusicModel = require("../models/music.model");

test("MusicModel expose imageURL et musicURL dans toJSON", () => {
  const music = new MusicModel({
    userId: "507f1f77bcf86cd799439011",
    title: "Track",
    desc: "Description",
    image: {
      filename: "cover.png",
      mimetype: "image/png",
      size: 1200,
      url: "/musics/cover.png",
    },
    music: {
      filename: "song.mp3",
      mimetype: "audio/mpeg",
      size: 4200,
      url: "/musics/song.mp3",
    },
  });

  const json = music.toJSON();

  assert.equal(json.imageURL, "/musics/cover.png");
  assert.equal(json.musicURL, "/musics/song.mp3");
  assert.equal("image" in json, false);
  assert.equal("music" in json, false);
});
