const swaggerJSDoc = require('swagger-jsdoc');

const options = {
  definition: {
    openapi: '3.0.0',
    info: {
      title: 'Spotify Backend API',
      version: '1.0.0',
      description: 'API documentation for authentication and music management endpoints.',
    },
    servers: [
      {
        url: 'http://localhost:5000',
        description: 'Local development server',
      },
    ],
    tags: [
      { name: 'Auth', description: 'User authentication and profile' },
      { name: 'Music', description: 'Music CRUD endpoints' },
    ],
    components: {
      schemas: {
        User: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '66f2dcdf8be4a0a90dd47b12' },
            nom: { type: 'string', example: 'Yahya' },
            phone: { type: 'string', example: '+2348012345678' },
            email: { type: 'string', example: 'yahya@example.com' },
          },
        },
        Music: {
          type: 'object',
          properties: {
            _id: { type: 'string', example: '66f2ed408be4a0a90dd47b89' },
            userId: { type: 'string', example: '66f2dcdf8be4a0a90dd47b12' },
            title: { type: 'string', example: 'My Track' },
            desc: { type: 'string', example: 'This is my first track' },
            artist: { type: 'string', example: 'Burna Boy' },
            imageURL: { type: 'string', nullable: true, example: '/musics/1711111111111-cover.jpg' },
            musicURL: { type: 'string', nullable: true, example: '/musics/1711111111111-track.mp3' },
            createdAt: { type: 'string', format: 'date-time' },
            updatedAt: { type: 'string', format: 'date-time' },
            __v: { type: 'number', example: 0 },
          },
        },
      },
    },
  },
  apis: ['./routers/*.js'],
};

module.exports = swaggerJSDoc(options);
