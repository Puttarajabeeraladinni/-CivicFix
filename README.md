# CivicFix – Smart Problem Reporting and Management System

CivicFix is a full-stack campus maintenance and complaint management platform built with **React + Vite**, **Java 21 + Spring Boot**, **Spring Security + JWT**, and **MySQL 8.4 + Hibernate ORM**.

## Run in Visual Studio Code (with Clickable `http://localhost:5173` Link)

1. Open the folder `C:\Users\Puttaraja\OneDrive\Desktop\CivicFix` in **Visual Studio Code**.
2. Choose either way to run:
   - **Option A — Press `F5` (`CivicFix: Full Stack (Run Backend + Frontend)`)**:
     Automatically starts MySQL (`3306`) and the Vite frontend (`5173`), launches Spring Boot (`8080`) in the debugger, logs the clickable `http://localhost:5173` URL in the console, and opens the website automatically.
   - **Option B — Press `Ctrl + Shift + B` (`CivicFix: Run Full Stack`)**:
     Runs [start-civicfix-vscode.ps1](start-civicfix-vscode.ps1) inside the VS Code Terminal and prints a clickable `http://localhost:5173` link.
   - **Option C — PowerShell Script**:
     Run `.\start-civicfix.ps1`.

## Demo Credentials

- **Student**: `aarav.sharma@civicfix.edu` / `Student@123`
- **IT Maintenance Staff**: `it.staff@civicfix.edu` / `Staff@123`
- **Campus Admin**: `admin@civicfix.edu` / `Admin@123`

## Project Structure

- `backend/` — Spring Boot 3.4 (Java 21) REST API + JPA + Security + MySQL
- `frontend/` — React 19 + Vite 6 + Axios + Lucide Icons
- `docs/schema.sql` — Reference MySQL DDL schema
- `.vscode/` — VS Code settings, build/run tasks, launch debuggers, and extensions
