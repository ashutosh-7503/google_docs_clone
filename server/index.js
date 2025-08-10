const express = require("express");
const mongoose = require("mongoose");
const authRouter = require("./routes/auth");
const cors=require("cors");
const documentRouter = require("./routes/document");
const http=require('http');
const Document = require("./models/document"); // Adjust the path if needed

const PORT = process.env.PORT || 3001;

const app = express();
var server=http.createServer(app);
var io=require("socket.io")(server);

app.use(cors());
app.use(express.json());
app.use(authRouter);
app.use(documentRouter);

const DB = "mongodb+srv://ashutoshdwivedi540:KnockOut%40101@cluster0.wvod0wn.mongodb.net/?retryWrites=true&w=majority&appName=Cluster0";

mongoose.connect(DB).then(() => {
    console.log("connected to database");
}).catch((err) => { console.log(err) });

io.on('connection',(socket)=>{
    console.log("connected "+socket.id);

    socket.on('join',(documentId)=>{
        socket.join(documentId);
        console.log('connected');
    });

    socket.on('typing',(data)=>{
        console.log('typing');
        socket.boradcast.to(data.room).emit("changes",data);
    });

    socket.on('save',(data)=>{
        saveData(data);
    });
});

const saveData =async (data)=>{
    let document=await Document.findById(data.room);
    document.connect=data.delta;
    document=await document.save();
}

server.listen(PORT, "0.0.0.0", () => {
    console.log(`connected at port ${PORT}`);
})