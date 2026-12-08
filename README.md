# SRP Shopping Pro

Responsive multi-vendor shopping starter built with Node.js, Express and plain HTML/CSS/JavaScript.

## Run locally
1. Install Node.js 18 or later.
2. Run \`npm install\`.
3. Copy \`.env.example\` to \`.env\` and configure a long random \`JWT_SECRET\`, \`ADMIN_EMAIL\`, and \`ADMIN_PASSWORD\`.
4. Run \`npm start\`.
5. Open \`http://localhost:3000\`.

The project does not include a dotenv dependency. Set environment variables in your shell or hosting provider's environment settings.

## Pages
- Storefront: \`/\`
- Admin: \`/admin.html\`
- Seller studio: \`/seller.html\`

## Included
- Responsive storefront, category filters, search and sorting
- Product details, wishlist and server-backed cart
- Customer registration, login and order history
- Cash on Delivery checkout with server-side stock checks
- Seller application, approval, product listings and inventory/order views
- Admin dashboard, vendor approval, product removal and order status updates
- Basic request throttling, security response headers, role checks and hashed passwords

## Important production notes
- The JSON file database is for demos and small tests only. It is not a production multi-instance database and needs persistent disk. For production use PostgreSQL with migrations, transactions and backups.
- Configure \`JWT_SECRET\`, \`ADMIN_EMAIL\`, \`ADMIN_PASSWORD\` and optionally \`CORS_ORIGIN\` as hosting secrets. Do not commit real secrets.
- Cash on Delivery is the only implemented payment method. No card/UPI transaction is charged or represented as paid.
- Payment gateway webhooks, shipping carrier integration, email/SMS verification, refunds, GST/tax configuration, product image uploads/storage, returns workflow, audit logs and production monitoring still require service configuration and implementation.
- Seller applications require administrator approval before seller dashboard access.
- Deploy with HTTPS and a persistent database before accepting real customer orders.
