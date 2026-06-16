# 🚀 Portfolio Deployment - Zero Config

**Your GitHub Username**: `103sunil`

This guide will get your API Monitoring System live in **10 minutes** with zero configuration.

---

## Step 1: Push to GitHub (2 minutes)

Open terminal in your project folder:

```bash
git init
git add .
git commit -m "Initial commit - API Monitoring System"
git branch -M main
git remote add origin https://github.com/103sunil/API-Monitoring-System.git
git push -u origin main
```

> If repo doesn't exist yet, create it at https://github.com/new

---

## Step 2: Deploy Backend to Railway (3 minutes)

1. Go to **https://railway.app**
2. Click **Login with GitHub** → Authorize
3. Click **+ New Project** → **Deploy from GitHub repo**
4. Find and select `API-Monitoring-System`
5. Click **Deploy**

Railway will automatically:
- ✅ Detect `server/package.json`
- ✅ Build and deploy the backend
- ✅ Give you a URL like `https://api-server-production.up.railway.app`

**Note the API URL** - you'll need it next.

---

## Step 3: Add Databases to Railway (1 minute)

In Railway dashboard:

1. Go to your project
2. Click **+ New** → **Database** → **PostgreSQL**
3. Click **+ New** → **Database** → **MongoDB**

Railway handles this automatically. No setup needed.

---

## Step 4: Deploy Frontend to Vercel (3 minutes)

1. Go to **https://vercel.com**
2. Click **Sign Up** → **Continue with GitHub**
3. Click **Add New** → **Project** → Select from GitHub
4. Find `API-Monitoring-System`
5. Click **Import**

**When it asks for settings:**
- **Root Directory**: `dashboard`
- **Build Command**: `npm run build`
- **Output Directory**: `dist`

Click **Deploy** → Done! 🎉

---

## Step 5: Connect Frontend to Backend

1. In Vercel dashboard, go to your project
2. Click **Settings** → **Environment Variables**
3. Add:
   ```
   VITE_API_URL = https://api-server-production.up.railway.app
   ```
4. Click **Deploy** again to rebuild

---

## Your Live URLs

- **Frontend (Dashboard)**: https://your-project.vercel.app
- **Backend (API)**: https://api-server-production.up.railway.app

---

## ✅ Verification

Once deployed, test:

```bash
# Test API is alive
curl https://api-server-production.up.railway.app/health

# Frontend should show login page
open https://your-project.vercel.app
```

---

## 📝 What's Happening Behind the Scenes?

- **Railway**: Runs your Node.js backend + PostgreSQL + MongoDB
- **Vercel**: Serves your React frontend
- **Both free tier**: Enough for portfolio projects

---

## 🔗 Important Links

- [Railway Dashboard](https://railway.app/dashboard)
- [Vercel Dashboard](https://vercel.com/dashboard)
- [GitHub Repo](https://github.com/103sunil/API-Monitoring-System)

---

## 📸 Put This on Your Resume

```
🔗 Live Project: https://your-project.vercel.app

Stack:
- React 18 + Vite (Frontend)
- Node.js + Express (Backend)
- PostgreSQL + MongoDB (Databases)
- RabbitMQ (Message Queue)
- Deployed on Railway + Vercel
```

---

## 🆘 If Something Goes Wrong

**Backend not deploying?**
- Check Railway logs: Click project → View logs
- Make sure `server/package.json` has `"start"` script

**Frontend shows 404 on routes?**
- Vercel auto-detects SPA routing ✓ Should work

**API not connecting?**
- Update `VITE_API_URL` environment variable in Vercel
- Rebuild the frontend

---

**That's it! Your portfolio project is live.** 🎉
