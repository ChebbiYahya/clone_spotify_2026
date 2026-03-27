const router = require("express").Router();
const UserController = require('../controllers/user.controller');

/**
 * @swagger
 * /auth/registration:
 *   post:
 *     summary: Register a new user
 *     tags: [Auth]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [nom, phone, email, password]
 *             properties:
 *               nom:
 *                 type: string
 *                 example: Yahya
 *               phone:
 *                 type: string
 *                 example: +2348012345678
 *               email:
 *                 type: string
 *                 example: yahya@example.com
 *               password:
 *                 type: string
 *                 example: pass1234
 *     responses:
 *       200:
 *         description: User registered
 *       500:
 *         description: Server error
 */
router.post('/registration',UserController.register);

/**
 * @swagger
 * /auth/login:
 *   post:
 *     summary: Login user and return JWT token
 *     tags: [Auth]
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             required: [email, password]
 *             properties:
 *               email:
 *                 type: string
 *                 example: yahya@example.com
 *               password:
 *                 type: string
 *                 example: pass1234
 *     responses:
 *       200:
 *         description: Login success
 *       500:
 *         description: Invalid credentials or server error
 */
router.post('/login',UserController.login);

/**
 * @swagger
 * /auth/getUserById/{id}:
 *   get:
 *     summary: Get a user by id
 *     tags: [Auth]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *         example: 66f2dcdf8be4a0a90dd47b12
 *     responses:
 *       200:
 *         description: User found
 *         content:
 *           application/json:
 *             schema:
 *               type: object
 *               properties:
 *                 status:
 *                   type: boolean
 *                 success:
 *                   $ref: '#/components/schemas/User'
 *       404:
 *         description: User not found
 */
router.get('/getUserById/:id', UserController.getUserById);

/**
 * @swagger
 * /auth/updateUserById/{id}:
 *   put:
 *     summary: Update user name and phone by id
 *     tags: [Auth]
 *     parameters:
 *       - in: path
 *         name: id
 *         required: true
 *         schema:
 *           type: string
 *         example: 66f2dcdf8be4a0a90dd47b12
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               nom:
 *                 type: string
 *                 example: New Name
 *               phone:
 *                 type: string
 *                 example: +2348000000000
 *     responses:
 *       200:
 *         description: User updated
 *       404:
 *         description: User not found
 */
router.put('/updateUserById/:id', UserController.updateUserById);

module.exports=router;
