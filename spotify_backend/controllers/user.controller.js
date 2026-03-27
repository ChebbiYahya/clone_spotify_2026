const UserService = require('../services/user.service.js');

exports.register = async(req,res,next)=>{
    try {
        const {nom,phone,email,password}=req.body;

        const successRes = await UserService.registerUser(nom,phone,email,password);

        res.json({status:true,success:"User Registered Successfully"});

    } catch (error) {
        next(error) ;
        
    }
}

exports.login = async (req,res,next)=>{
    try {
        const{email,password}=req.body;
        const user =await UserService.checkuser(email);
        if(!user){
            throw new Error('User dont exist');
        }
        const isMatch =await user.comparePassword(password);
        if(isMatch==false){
            throw new Error('Passwod Invalid');
        }
        let tokenData = {_id:user._id,email:user.email}
        const token = await UserService.generateToken(tokenData,"secretKey",'1h');
        res.status(200).json({status:true,token:token});
    } catch (error) {
        next(error) ;
    }
}

exports.getUserById = async (req, res, next) => {
    try {
        const { id } = req.params;
        const user = await UserService.getUserById(id);
        if (!user) {
            return res.status(404).json({ status: false, message: "User not found" });
        }
        res.json({ status: true, success: user });
    } catch (error) {
        next(error);
    }
};

exports.updateUserById = async (req, res, next) => {
    try {
        const { id } = req.params;
        const { nom, phone, idcard } = req.body;
        const updatedUser = await UserService.updateUserById(id, nom, phone);
        if (!updatedUser) {
            return res.status(404).json({ status: false, message: "User not found" });
        }
        res.json({ status: true, success: updatedUser });
    } catch (error) {
        next(error);
    }
};