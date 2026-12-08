# Deployment notes

## Current runtime
This repository is a Node.js/Express application. GitHub Pages cannot run its API server. Use a Node/Docker host.

## Render starter
A render.yaml blueprint and Dockerfile are included as a free-tier deployment starting point. In Render, create a Blueprint from this repository and supply ADMIN_EMAIL and ADMIN_PASSWORD as secrets.

## Important data warning
The current server still uses a local JSON file (data.json). Free ephemeral web instances can lose local files on restart/redeploy and do not provide a production database. Do not accept real orders on this deployment until the API has been migrated to a persistent PostgreSQL database and tested. The PostgreSQL schema groundwork is in supabase/migrations/.

## Required before launch
- Restore and activate the intended Supabase project, apply and verify the migration, then migrate API reads/writes and authentication from the demo JSON/JWT store to Supabase/Postgres.
- Add a server-only payment gateway integration with verified signed webhooks and idempotent order/payment updates. Never put provider secret keys in browser code.
- Create and configure the product image storage bucket with upload policies and file-type/size limits.
- Connect a courier account, implement shipment creation and authenticated webhook tracking.
- Set a custom domain and HTTPS, then run end-to-end tests for registration, cart, stock, order, payment, cancellation, seller and admin flows.

The included Render file is not a completed production deployment. It is a hosting blueprint only.
