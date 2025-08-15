# Google Docs Clone – Backend

A responsive, cross-platform **Google Docs Clone** backend built using **Node.js, Express, MongoDB, and Socket.io**, designed for real-time collaborative editing.  
This backend powers features like Google Authentication (without Firebase), JWT-based authentication, document management, and live multi-user editing.

---

## Features
- **Google OAuth Authentication** (without Firebase)
- **JWT-based Auth Middleware** to protect APIs
- **MongoDB** for storing user and document data
- **Real-time Collaboration** using **Socket.io**
- **Create, Update, and Share Documents**
- **Auto-Save** during editing
- **Supports Unlimited Concurrent Editors**
- **REST APIs** for user and document management

---

## Tech Stack
- **Node.js** – JavaScript runtime
- **Express.js** – Web framework for building APIs
- **MongoDB** – NoSQL database for storing documents and users
- **Mongoose** – ODM for MongoDB
- **Socket.io** – Real-time bi-directional communication
- **Google APIs** – For OAuth login

---

## Backend Architecture

### 1. Authentication
- Google OAuth flow handled entirely in Node.js (no Firebase dependency)
- JWT tokens generated upon login
- Tokens stored in client for persistent sessions

### 2. Document Management
- Create new documents with default titles
- Update titles and content
- Share document links for collaboration
- Fetch user-specific document lists

### 3. Real-time Collaboration
- Socket.io rooms for each document
- Broadcast text updates to all connected users in a room
- Auto-save triggered periodically and on conten

### 4. API Endpoints
| Method | Endpoint            | Description |
|--------|--------------------|-------------|
| POST   | `/api/signup`      | Sign in/up using Google OAuth |
| GET    | `/api/docs/me`     | Get all documents created by the logged-in user |
| POST   | `/api/docs/create` | Create a new document |
| PUT    | `/api/docs/:id`    | Update document title/content |
| GET    | `/api/docs/:id`    | Fetch a specific document for editing |
