# LaundryKu — Halaman Pelacakan Customer (Web)

Aplikasi Next.js App Router untuk halaman pelacakan pesanan publik `/lacak/[token]`.

## Menjalankan Secara Lokal

1. Salin `.env.example` menjadi `.env.local` dan isi variabel Supabase:
   ```bash
   cp .env.example .env.local
   ```
2. Pasang dependensi dan jalankan server pengembangan:
   ```bash
   npm install
   npm run dev
   ```
3. Buka `http://localhost:3000/lacak/<public_token>`.

## Variabel Lingkungan

- `NEXT_PUBLIC_SUPABASE_URL`: URL proyek Supabase Anda.
- `SUPABASE_SERVICE_ROLE_KEY`: Service Role Key Supabase (**hanya digunakan di sisi server**, jangan pernah diekspos ke client atau di-commit).

## Deploy ke Vercel

1. Impor repositori ke Vercel dan atur **Root Directory** ke `web`.
2. Tambahkan Environment Variables di Vercel Project Settings:
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `SUPABASE_SERVICE_ROLE_KEY`
3. Gunakan pengaturan default Next.js (`npm run build` / `next build`), lalu klik **Deploy**.
4. Setelah deploy selesai, set `TRACKING_BASE_URL` di aplikasi Flutter ke domain Vercel Anda (mis. `https://laundryku.id`).
