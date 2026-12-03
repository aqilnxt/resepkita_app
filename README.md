# ResepKita

Aplikasi katalog resep masakan dunia. Kamu bisa mencari resep, membaca bahan dan langkah memasaknya, lalu menyimpannya ke daftar **Rencana Masak** di akunmu beserta catatan pribadi.

Proyek Akhir Mandiri Bootcamp Flutter SMK Sanbercode.

## Wireframe

Rancangan 5 layar beserta alur navigasinya ada di [docs/wireframe](docs/wireframe/).

![Wireframe ResepKita](docs/wireframe/wireframe-resepkita.png)

## Sumber data

[TheMealDB API](https://www.themealdb.com/api.php), gratis dan tanpa API key.

| Kebutuhan | Endpoint |
|---|---|
| Daftar & cari resep | `GET /search.php?s={kata}` |
| Detail resep | `GET /lookup.php?i={id}` |
| Daftar kategori | `GET /categories.php` |
| Resep per kategori | `GET /filter.php?c={kategori}` |
