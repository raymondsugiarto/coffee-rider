# Environment Configuration

This project uses environment variables to manage different configurations for development and production.

## Setup

1. Copy `.env.example` to `.env` for development:
   ```bash
   cp .env.example .env
   ```

2. Update the `BASE_URL` in `.env` with your development API URL

## Environment Files

- `.env` - Development environment (not committed to git)
- `.env.production` - Production environment (not committed to git)
- `.env.example` - Example file showing required variables (committed to git)

## Building for Production

To build the app with production environment:

1. Update `.env.production` with your production API URL:
   ```
   BASE_URL=https://your-production-api.com
   ```

2. Build the APK:
   ```bash
   # For production build, temporarily copy .env.production to .env
   cp .env.production .env
   flutter build apk --release
   
   # Restore development environment
   cp .env.example .env
   ```

Or use build scripts (recommended):

### Build Scripts

Create these scripts in your project root:

**build-dev.sh** (Development):
```bash
#!/bin/bash
cp .env.example .env
flutter build apk --release
```

**build-prod.sh** (Production):
```bash
#!/bin/bash
cp .env.production .env
flutter build apk --release
cp .env.example .env  # Restore dev env
```

Make them executable:
```bash
chmod +x build-dev.sh build-prod.sh
```

## Environment Variables

### BASE_URL
The base URL for the API server.

- **Development**: `http://127.0.0.1:3030` (automatically converted to `10.0.2.2` on Android emulator)
- **Production**: Your production API URL (e.g., `https://api.yourdomain.com`)

## Notes

- The app automatically handles Android emulator localhost conversion (127.0.0.1 → 10.0.2.2)
- Never commit `.env` or `.env.production` files to version control
- Always keep `.env.example` updated with required variables
