# SRP Shopping

Responsive multi-vendor shopping starter built with Node.js, Express and plain HTML/CSS/JavaScript.

## Run locally
1. Install Node.js 18 or newer.
2. Run `npm install`.
3. Copy `.env.example` to `.env` and set strong, unique values.
4. Run `npm start`.
5. Visit `http://localhost:3000`.

## Pages
- Storefront: `/`
- Admin: `/admin.html`
- Seller studio: `/seller.html`
- Cart / checkout / account: `/cart.html`, `/checkout.html`, `/profile.html`

## Current functionality
- Responsive storefront, category filters, search and sorting.
- Customer registration and login, server-side cart, wishlist saved in browser.
- Product details, quantity controls, COD checkout and order history.
- Seller application with approval workflow, seller dashboard and product listings.
- Admin dashboard, vendor approval, catalogue moderation and order status controls.
- API input limits, password hashing, login throttling, role checks and basic security headers.

## Important production limitations
- The JSON file store is for demos/small local testing only; it is not safe for concurrent production traffic or multi-instance hosting. Move to PostgreSQL with migrations and backups before launch.
- Cash on Delivery is the only active checkout method. No card/UPI payment is collected or represented as paid. Add a real gateway with server-side signature verification and webhooks before enabling online payments.
- Shipping labels, courier tracking, refunds, tax invoices, email/SMS OTP, image upload/storage, returns automation, reviews and chat support require external services or further implementation.
- Configure HTTPS, a strong `JWT_SECRET`, `ADMIN_EMAIL`, `ADMIN_PASSWORD`, secure hosting, monitoring and database backups. Never commit your `.env` file.
- Admin access is bootstrapped only from the environment variables above. No default admin password is shipped.

## Deployment
A GitHub commit does not prove that a hosting provider has deployed it. Check your hosting build logs and test the live site after deployment.
