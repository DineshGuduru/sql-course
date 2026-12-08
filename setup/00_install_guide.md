# PostgreSQL & pgAdmin 4 Installation Guide

> **Choose ONE option below.** Every query in this repository runs identically on **PostgreSQL 14, 15, and 16+** on macOS, Windows, and Linux.

| Option | Best For | Time | Auto-loads `novamart`? |
| --- | --- | --- | --- |
| **Option A: Docker Compose** *(Recommended)* | Fastest zero-config setup across Mac, Windows & Linux | ~2 min | **Yes (automatic!)** |
| **Option B: Docker CLI (Step-by-Step)** | Learning Docker networking & volumes (matches [YouTube video](https://www.youtube.com/watch?v=ra3XURyg3W0)) | ~5 min | Manual SQL run |
| **Option C: Native macOS Installer** | Running Postgres without Docker (matches [YouTube video](https://www.youtube.com/watch?v=UbubT-em2PI)) | ~5 min | Manual SQL run |
| **Option D: Native Windows Installer** | Standard Windows desktop install | ~5 min | Manual SQL run |

---

## Option A: Docker Compose (Recommended — 1 Command)

**Prerequisites:** Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and make sure it is running.

```bash
# 1. Clone the repository
git clone https://github.com/DineshGuduru/sql-course.git
cd sql-course

# 2. Start PostgreSQL 16 + pgAdmin 4 in the background
docker compose up -d

# 3. Verify both containers are healthy
docker compose ps
```

When `pgdb` starts for the first time, it automatically creates the **`novamart`** database and runs [`01_novamart_full_setup.sql`](./01_novamart_full_setup.sql) to populate all 7 tables.

### Connecting pgAdmin 4 to PostgreSQL (Docker)

1. Open your browser to **http://localhost:8080**
2. Log in with:
   - **Email:** `admin@admin.com`
   - **Password:** `root`
3. In the **Object Explorer** (left sidebar), right-click **Servers** → **Register** → **Server...**
4. On the **General** tab:
   - **Name:** `pgdb`
5. On the **Connection** tab:
   - **Host name/address:** `pgdb` *(use the Docker service name, NOT `localhost`!)*
   - **Port:** `5432`
   - **Maintenance database:** `postgres`
   - **Username:** `root`
   - **Password:** `root` *(check **Save password** for local convenience)*
6. Click **Save**. Expand **Servers → pgdb → Databases → novamart → Schemas → public → Tables** to confirm all 7 tables appear.

### Useful Docker Compose Commands

```bash
# Stop containers (keeps your database data safe)
docker compose down

# View logs
docker compose logs -f pgdb

# Open an interactive psql terminal directly inside the container
docker exec -it pgdb psql -U root -d novamart

# Full factory reset (DELETES stored data and re-runs seed script on next `up`)
docker compose down -v
docker compose up -d
```

---

## Option B: Step-by-Step Docker CLI (Manual Network & Containers)

Video walkthrough: [Install PostgreSQL and pgAdmin using Docker in Mac](https://www.youtube.com/watch?v=ra3XURyg3W0) *(fixes path portability from the earlier gist)*.

```bash
# 1. Create a dedicated bridge network so pgAdmin can talk to Postgres by container name
docker network create pg-network
docker network ls

# 2. Run PostgreSQL 16 with a named persistent volume
docker run -d \
  --name pgdb \
  -e POSTGRES_USER=root \
  -e POSTGRES_PASSWORD=root \
  -e POSTGRES_DB=novamart \
  -v pg_data:/var/lib/postgresql/data \
  -p 5432:5432 \
  --network pg-network \
  postgres:16

# 3. Run pgAdmin 4 on http://localhost:8080
docker run -d \
  --name pgadmin \
  -p 8080:80 \
  -e PGADMIN_DEFAULT_EMAIL=admin@admin.com \
  -e PGADMIN_DEFAULT_PASSWORD=root \
  --network pg-network \
  dpage/pgadmin4:latest

# 4. Check running containers
docker ps

# 5. Clean up when switching to Docker Compose
docker stop pgdb pgadmin
docker rm pgdb pgadmin
```

> **Note for PowerShell on Windows:** Replace the `\` line-continuation characters with backticks `` ` ``.

---

## Option C: Native Installation on macOS

Video walkthrough: [Install PostgreSQL and pgAdmin in Mac](https://www.youtube.com/watch?v=UbubT-em2PI)

1. Download the official macOS installer from [postgresql.org/download/macosx](https://www.postgresql.org/download/macosx/) (EDB Installer, **PostgreSQL 16**).
2. Run the `.dmg` installer and keep these components checked:
   - **PostgreSQL Server**
   - **pgAdmin 4**
   - **Command Line Tools** (`psql`)
   *(You can skip Stack Builder for this course.)*
3. Set a superuser password for the default `postgres` user (remember it!).
4. Keep the default port **`5432`**.
5. Launch **pgAdmin 4** from Applications, enter your master password, and connect to **PostgreSQL 16** using:
   - **Host:** `localhost`
   - **Port:** `5432`
   - **Username:** `postgres`
   - **Password:** *(the password you set in step 3)*

*Homebrew alternative:*
```bash
brew install postgresql@16
brew services start postgresql@16
brew install --cask pgadmin4
```

---

## Option D: Native Installation on Windows

1. Download the Windows x86-64 installer from [postgresql.org/download/windows](https://www.postgresql.org/download/windows/) (EDB Installer, **PostgreSQL 16**).
2. Keep **PostgreSQL Server**, **pgAdmin 4**, and **Command Line Tools** selected.
3. Choose a superuser password for `postgres` and keep port **`5432`**.
4. Open **pgAdmin 4** from the Start Menu and connect to `localhost:5432` with user `postgres`.

---

## Loading the `novamart` Database Manually (Options B, C, D)

1. In **pgAdmin 4**, right-click **Databases** → **Create → Database...**, name it `novamart`, click **Save**.
2. Right-click **`novamart`** → **Query Tool**.
3. Click the **Open File** folder icon, select [`setup/01_novamart_full_setup.sql`](./01_novamart_full_setup.sql), and press **F5** (or click the **▶ Execute script** button).
4. Verify the bottom **Data Output** pane shows all 7 tables:

| Table | Rows |
| --- | ---: |
| `categories` | 12 |
| `products` | 100 |
| `customers` | 30 |
| `employees` | 15 |
| `orders` | 180 |
| `order_items` | 393 |
| `product_reviews` | 60 |

*Or via command line (`psql`):*
```bash
psql -U postgres -c "CREATE DATABASE novamart;"
psql -U postgres -d novamart -f setup/01_novamart_full_setup.sql
```

---

## Quick pgAdmin 4 Tips Used in This Course

- **Run ONE query from a large file:** Highlight the exact query you want to run, then click **▶ Execute script** (`F5`). If nothing is highlighted, pgAdmin 4 runs the *entire* file!
- **Refresh Object Explorer:** After running `CREATE` / `ALTER` / `DROP`, right-click **Databases** or **Tables** → **Refresh (`F5`)** to see updated objects.
- **Check active database:** Always inspect the tab title (e.g., `novamart/root@pgdb`) to confirm your query is running against **`novamart`**, not the default `postgres` database.
- **Cannot drop a database?** PostgreSQL blocks `DROP DATABASE` while any Query Tool tab is connected to it (`SQL state: 55006`). Close open tabs for that database or disconnect it first, then run `DROP DATABASE` from a Query Tool connected to `postgres`.

---

## Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| `port 5432 already allocated` | Local Postgres is already running on port 5432 | Change `POSTGRES_PORT=5433` in `.env` or stop local Postgres |
| `could not connect to server: localhost` in Docker pgAdmin | Inside the `pgadmin` container, `localhost` means *itself* | Set **Host name/address** to `pgdb` (not `localhost`) |
| `relation "products" does not exist` | Query Tool is connected to `postgres` instead of `novamart` | Right-click `novamart` → **Query Tool** and re-run |
| `database is being accessed by other users` | An active tab/connection is open on that DB | Close tabs on that DB, right-click DB → **Disconnect**, or run `DROP DATABASE test_db WITH (FORCE);` (Postgres 13+) |
