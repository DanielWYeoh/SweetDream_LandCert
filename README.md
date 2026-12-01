# LANCERT — Maps Update

This package keeps the existing LANCERT frontend and backend, and adds a Google Maps view for registered land records.

## What changed

- Added an embedded Google Maps view centered on the selected certificate's coordinates.
- Added **Map** and **Satellite** viewing modes.
- Added search by certificate number or location.
- Added a registered land records selector.
- Added a selected property panel with certificate and location details.
- Added an **Open in Google Maps** link for the selected location.
- The backend retrieves map records from MySQL through `GET /api/map/certificates`.
- The map API returns map-related fields and does not expose the owner's name.

## 1. Install and run backend

In a terminal opened inside `BackEnd`:

```powershell
npm install
npm start
```

The API should report that it is connected to `lancert_db` and listening on port 3000.

## 2. Run the frontend

Open `FrontEnd/index.html` with VS Code Live Server.

For laptop-only testing, `http://127.0.0.1:5500/FrontEnd/index.html` is fine.

## 3. Use the Map page

1. Open the **Map** page.
2. Choose **Map** or **Satellite** view.
3. Search by certificate number or location, or select a record from the registered land records list.
4. Review the selected property details.
5. Select **Open in Google Maps** to view its coordinates in Google Maps.

## Important security note

This is a project/demo map feature, not an official land registry. The map displays registered coordinate points only; it does not define or verify cadastral boundaries or prove land ownership. Before using real personal records, add staff authentication/authorization and user ownership checks. Keep `BackEnd/.env` private and do not include it in public/shared packages.