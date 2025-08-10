const express = require("express");
const Document = require("../models/document");
const documentRouter = express.Router();
const auth = require('../middleware/auth');
const mongoose = require('mongoose')

documentRouter.post('/doc/create', auth, async (req, res) => {
   try {
      const { createdAt } = req.body;
      let document = new Document({
         uid: req.user,
         title: 'Untitled Document',
         createdAt,
      });
      document = await document.save();
      res.json(document);
   } catch { e } {
      res.status(500).json({ "error": e.message });
   }
});

documentRouter.get('/docs/me', auth, async (req, res) => {
   try {
      let documents = await Document.find({ uid: req.user });
      // console.log(documents);
      res.json(documents);
   } catch (error) {
      res.status(500).json({ "error": error.message });
   }
});

documentRouter.get('/docs/:id', auth, async (req, res) => {
   try {
      const rawId = String(req.params.id || "");
      const id = decodeURIComponent(rawId.replace(/[{}]/g, ""));
      console.log(id);
      if (!mongoose.isValidObjectId(id)) {
         return res.status(400).json({ error: "Invalid document id" });
      }
      const document = await Document.findById(id);
      if (!document) return res.status(404).json({ error: "Document not found" });

      res.json(document);
   } catch (error) {
      console.error(error);
      res.status(500).json({ error: error.message });
   }
});

documentRouter.post('/doc/title', auth, async (req, res) => {
   try {
      console.log('hello')
      var { id, title } = req.body;
      id = decodeURIComponent(id);
      id = id.replace(/[{}]/g, "").trim();
      console.log(id);
      console.log(title);
      const document = await Document.findByIdAndUpdate(
         id,
         { $set: { title: title.trim() } },
         { new: true, returnDocument: 'after', runValidators: true }
      );
      console.log(document);
      res.json(document);
   } catch (error) {
      res.status(500).json({ "error": error.message });
   }
});

module.exports = documentRouter;