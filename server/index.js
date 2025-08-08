const express = require("express");
const mongoose = require("mongoose");
const authRouter = require("./routes/auth");
const cors=require("cors");
const documentRouter = require("./routes/document");

const PORT = process.env.PORT || 3001;

const app = express();

app.use(cors());
app.use(express.json());
app.use(authRouter);
app.use(documentRouter);

const DB = "mongodb+srv://ashutoshdwivedi540:KnockOut%40101@cluster0.wvod0wn.mongodb.net/?retryWrites=true&w=majority&appName=Cluster0";

mongoose.connect(DB).then(() => {
    console.log("connected to database");
}).catch((err) => { console.log(err) });

app.listen(PORT, "0.0.0.0", () => {
    console.log(`connected at port ${PORT}`);
})