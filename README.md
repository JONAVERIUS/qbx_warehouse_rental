# Warehouse Rental Script Documentation

## Overview
This is a FiveM resource script for a warehouse rental system in GTA V role-playing servers. Players can rent private warehouses to store items, extend their rental periods, or cancel rentals. The script integrates with QBX Core, OX Inventory, OX Target, OX Lib, and OX MySQL.

## Features
- **Warehouse Rental**: Players can rent warehouses for a specified number of days at a cost of $25 per day.
- **Rental Extension**: Extend existing rentals by additional days.
- **Rental Cancellation**: Cancel rentals, which permanently deletes all stored items.
- **Private Stashes**: Each rented warehouse provides a private stash with 70 slots and a weight limit of 100,000,000 units.
- **Blips and Interaction Zones**: Warehouses are marked on the map with blips, and players interact via OX Target zones.
- **Database Integration**: Uses MySQL to store rental information, including citizen ID, warehouse ID, stash ID, and expiration date.

## Dependencies
- **qbx_core**: For player data management.
- **ox_inventory**: For inventory and stash functionality.
- **ox_target**: For interaction zones.
- **ox_lib**: For UI menus, dialogs, and notifications.
- **oxmysql**: For database operations.

## Installation
1. Ensure all dependencies are installed on your FiveM server.
2. Place the script folder in your server's resources directory.
3. Add `ensure mx_warehouse_rental` (or the folder name) to your server.cfg.
4. Run the provided `db.sql` file on your database to create the necessary table.
5. Configure the script via `config.lua` if needed.

## Configuration
The `config.lua` file contains the following settings:
- **RentPrice**: Cost per day ($25).
- **Blip**: Configuration for map blips (sprite, color, scale, display, label).
- **Stash**: Stash properties (slots: 70, weight: 100,000,000).
- **Locations**: List of warehouse locations with ID, label, coordinates, size, and rotation.

## File Structure
- `fxmanifest.lua`: Resource manifest defining scripts and dependencies.
- `config.lua`: Configuration file for prices, blips, stashes, and locations.
- `db.sql`: SQL script to create the `warehouse_rentals` table.
- `client/main.lua`: Client-side logic for UI, blips, and interactions.
- `server/main.lua`: Server-side logic for database operations, rental management, and stash registration.

## Database Schema
The `warehouse_rentals` table stores:
- `id`: Auto-increment primary key.
- `citizenid`: Player's citizen ID.
- `warehouse_id`: Unique warehouse identifier.
- `stash_id`: Associated stash ID.
- `expires_at`: Timestamp for rental expiration.
- Unique constraint on (`citizenid`, `warehouse_id`) to prevent duplicate rentals.

## Usage
1. Players approach a warehouse location marked by a blip.
2. Interact with the zone to open the rental menu.
3. If not rented, players can rent the warehouse for a number of days.
4. If rented, players can open the stash, view rental info, extend the rental, or cancel it.
5. Rentals expire automatically, and expired warehouses cannot be accessed until extended.

## Events and Callbacks
- **Client Events**:
  - `gudang:client:openInventory`: Opens the stash inventory.
- **Server Events**:
  - `gudang:rent`: Initiates a new rental.
  - `gudang:extend`: Extends an existing rental.
  - `gudang:stopRent`: Cancels a rental and clears the stash.
  - `gudang:openStash`: Verifies rental status and opens the stash.
- **Callbacks**:
  - `gudang:checkRental`: Checks if a warehouse is rented by the player and returns status.

## Notes
- Rentals are per player per warehouse; one player cannot rent the same warehouse twice.
- Canceling a rental permanently deletes all items in the stash.
- The script uses OX Lib for user-friendly dialogs and notifications.
- Ensure proper permissions and server-side validation to prevent exploits.

## Author
JONAVERIUS

## Version
1.0.0

## Video Preview

Tambahkan preview video YouTube di dokumentasi atau halaman web Anda menggunakan snippet ringan berikut. Snippet ini menampilkan thumbnail statis dan hanya membuat iframe YouTube saat pengguna mengkliknya (mengurangi beban saat halaman dimuat).

- Video: https://youtu.be/vOsEqNv6PyQ

Contoh HTML (tempel di tempat yang Anda inginkan):

```html
<!-- YouTube preview container: ganti data-id dengan ID video (contoh: vOsEqNv6PyQ) -->
<div class="yt-preview" data-id="vOsEqNv6PyQ">
  <img class="yt-thumb" src="https://i.ytimg.com/vi/vOsEqNv6PyQ/hqdefault.jpg" alt="Video Preview" />
  <div class="yt-play-overlay">▶</div>
</div>
```

CSS minimal (letakkan di stylesheet Anda):

```css
.yt-preview { position: relative; max-width: 560px; cursor: pointer; display:inline-block; }
.yt-preview .yt-thumb { display:block; width:100%; height:auto; }
.yt-preview .yt-play-overlay { position:absolute; left:50%; top:50%; transform:translate(-50%,-50%); font-size:48px; color:rgba(255,255,255,0.9); text-shadow:0 2px 6px rgba(0,0,0,0.6); }
```

JavaScript ringan (letakkan sebelum penutup </body> atau di file JS Anda):

```javascript
document.addEventListener('click', function (e) {
  const preview = e.target.closest('.yt-preview');
  if (!preview) return;
  const id = preview.dataset.id;
  const iframe = document.createElement('iframe');
  iframe.width = '100%';
  iframe.height = '315';
  iframe.frameBorder = '0';
  iframe.allow = 'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture';
  iframe.allowFullscreen = true;
  iframe.src = 'https://www.youtube.com/embed/' + encodeURIComponent(id) + '?autoplay=1';
  // ganti konten preview dengan iframe
  preview.innerHTML = '';
  preview.appendChild(iframe);
});
```

Catatan singkat:
- Ganti `data-id` dengan ID video YouTube (untuk `https://youtu.be/vOsEqNv6PyQ`, ID = `vOsEqNv6PyQ`).
- Snippet ini aman untuk dokumentasi statis dan dapat di-embed ke halaman resource Anda.
