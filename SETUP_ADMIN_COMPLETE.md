# Complete Admin Setup Guide

The admin system uses **environment variable credentials**, not database login!

## Step 1: Get Your User ID from Database

Run this in **Supabase SQL Editor**:

```sql
SELECT id FROM public.profiles WHERE email = 'talkfriendly1@gmail.com';
```

**Copy the UUID that it returns** (something like: `123e4567-e89b-12d3-a456-426614174000`)

---

## Step 2: Generate Admin Credentials

Run this command in your terminal:

```bash
npx tsx scripts/generate-admin-credentials.ts
```

It will ask you:
1. **Admin username:** Enter `admin` (or whatever you want)
2. **Admin password:** Enter a secure password (min 8 chars)
3. **Confirm password:** Re-enter the same password
4. **Admin user UUID:** Paste the UUID from Step 1

It will output something like:
```
ADMIN_CREDENTIALS="admin:a1b2c3d4...:123e4567-e89b-12d3-a456-426614174000"
```

---

## Step 3: Add to .env.local

Open `.env.local` file and add the line at the bottom:

```env
# Admin Credentials
ADMIN_CREDENTIALS="admin:a1b2c3d4...:your-uuid-here"
```

(Use the EXACT line that the script gave you)

---

## Step 4: Restart Your Dev Server

Stop your current server (Ctrl+C) and restart:

```bash
npm run dev
```

---

## Step 5: Login to Admin Panel

1. Go to: `http://localhost:3000/admin/login`
2. Enter:
   - **Username:** `admin` (or whatever you chose)
   - **Password:** (the password you set)
3. Click "Sign In to Admin Portal"
4. You'll be redirected to: `http://localhost:3000/admin/dashboard`

---

## What You'll See on Admin Dashboard:

✅ Total users, listeners, appointments  
✅ Revenue metrics  
✅ User growth charts  
✅ Pending listener applications to approve/reject  
✅ Recent activity  

---

## If You Get Errors:

- **"Admin authentication is not configured"** → You didn't add ADMIN_CREDENTIALS to .env.local or didn't restart server
- **"Invalid credentials"** → Check username/password
- **"Admin account not found"** → Run the CREATE_ADMIN_CORRECT.sql to set account_type='admin'

---

## Summary:

1. ✅ Get user ID from database
2. ✅ Run `npx tsx scripts/generate-admin-credentials.ts`
3. ✅ Add output to `.env.local`
4. ✅ Restart server
5. ✅ Login at `/admin/login`
