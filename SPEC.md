# Sarawak Crafts - Project Specification

## 1. Project Overview
Sarawak Crafts is a proposed e-commerce website
for showcasing and selling Sarawak handicrafts.

## 2. Project Objectives
- Promote Sarawak handicrafts and local culture.
- Provide a user-friendly online shopping experience.
- Support product browsing and order management.

## 3. Technology Stack
- Frontend: HTML, CSS, Bootstrap, and JavaScript
- Backend: PHP with PDO
- Database: MySQL/MariaDB
- Local Server: XAMPP
- Version Control: Git and GitHub

## 4. System Modules
- User Authentication
- Product Catalog
- Shopping Cart
- Checkout and simulated payment (pending manual verification)
- Admin Portal for products, categories, inventory, orders, members, media, and reports
- Database Management

## 5. Folder Structure
- config/ - System and database configuration
- includes/ - Reusable PHP components
- assets/ - CSS, JavaScript and images
- modules/catalog/ - Product catalogue and details
- modules/auth/ - Login, registration and account management
- modules/cart/ - Shopping cart
- modules/checkout/ - Reserved Checkout location
- modules/admin_dashboard/ - Protected administration modules
- database/ - Schema, migrations, and test fixtures

## 6. Development Guidelines
- Use GitHub for version control.
- Develop features in separate branches.
- Use meaningful commit messages.
- Review changes before merging into main.

## 7. Team Responsibilities
To be confirmed.

## 8. Project Status
The Admin Portal and storefront through the cart passed local regression testing.
Authenticated members and admins share checkout and personal orders. Guest browsing is public. See PURCHASE.md for pending verification, migration and simulated payment limits. Hosted smoke testing is pending.

See [README.md](README.md) for setup, administrator instructions, migration and the demonstration checklist.

## 9. Local database baseline

The selected database receives ten InnoDB tables from database/schema.sql including migrations 005–007. Existing installations still require a separate migration review. The optional database/seed.sql is scoped to an empty sarawak_crafts_test database. It covers all seven order states across six calendar months, personal notifications and administrative changes. See [manual baselines](MANUAL-QA.md#local-demo-baseline) for the expected dashboard and report values. Live import and acceptance remain pending.
