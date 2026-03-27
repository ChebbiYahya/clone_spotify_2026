const UserModel = require('../models/user.model.js');
const jwt=require('jsonwebtoken');

class UserService{
    static async registerUser(nom, phone,email, password){
        try {
            const createUser = new UserModel({nom, phone,email,password});
            return await createUser.save();
        } catch (error) {
            next(error) ;
        }
    }

    static async checkuser(email){
        try {
            return await UserModel.findOne({email});
        } catch (error) {
            next(error) ;
        }
    }
    static async generateToken(tokenData,secretKey,jwt_expire){
        return jwt.sign(tokenData,secretKey,{expiresIn:jwt_expire});
    }

    static async getUserById(userId) {
        try {
            return await UserModel.findById(userId);
        } catch (error) {
            throw error;
        }
    }

    static async updateUserById(userId, nom, phone) {
        try {
            return await UserModel.findByIdAndUpdate(userId, { nom, phone }, { new: true });
        } catch (error) {
            throw error;
        }
    }
}
module.exports = UserService; 
