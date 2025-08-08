// require("dotenv").config();
const express = require("express");
const User = require("../models/user");
const jwt=require("jsonwebtoken");
const auth = require("../middleware/auth");


const authRouter = express.Router();

authRouter.post('/api/signup', async (req, res) => {
    try {
        // console.log(req.body);
        const { name, email, profilePic } = req.body;
        let user = await User.findOne({ email: email });
        if (!user) {
            user = new User({
                name,
                email,
                profilePic
            });
            user = await user.save();
        }
        const token=jwt.sign({id: user._id},"passwordKey");
        res.json({ user,token });
    } catch (e) {
        res.status(500).json({"error": e.message});
    }
});

authRouter.get('/',auth,async (req,res)=>{
    try {
        const user=await User.findById(req.user);
        res.json({user,token: req.token});
    } catch (e) {
        res.status(500).json({"error": e.message});
    }

});

module.exports = authRouter;