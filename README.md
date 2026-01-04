# MMORPG Database Project

## Description
This project contains a database design for a **Massive Multiplayer Online Role Playing Game (MMORPG)**. The database manages player accounts, characters, in-game items, inventories, teams, and error logs. It ensures the proper management of accounts, character data, and game mechanics for a seamless multiplayer experience.

The project is designed to handle:

- **Player accounts** with unique usernames.
- **Subscription management**, blocking accounts when the subscription expires.
- **Characters** with names, team affiliations, and skill levels.
- **Items and inventories**, allowing multiple characters to own the same items and tracking quantities in inventory slots.
- **Error logging**, with types for easy identification and tracking of game issues.

---

## Database Structure

### **Tables Overview**

1. **Accounts**
   - Stores player account information.
   - Fields:
     - `account_id` (Primary Key)
     - `username` (Unique)
     - `subscription_end_date`
     - `account_status` (Active/Blocked)

2. **Characters**
   - Stores all characters created by a player.
   - Fields:
     - `character_id` (Primary Key)
     - `character_name`
     - `team`
     - `skill_level`
     - `account_id` (Foreign Key → Accounts)

3. **Items**
   - Stores all types of items available in the game.
   - Fields:
     - `item_id` (Primary Key)
     - `item_name`
     - `item_type`

4. **Inventories**
   - Links characters to their items and tracks quantity.
   - Each character has 8 inventory slots.
   - Fields:
     - `inventory_id` (Primary Key)
     - `character_id` (Foreign Key → Characters)
     - `item_id` (Foreign Key → Items)
     - `slot_number` (1-8)
     - `quantity`

5. **Error_Log**
   - Records errors that occur while playing the game.
   - Fields:
     - `error_id` (Primary Key)
     - `error_type` (e.g., Connection, Payment, Gameplay)
     - `error_description`
     - `date_occurred`

---

## How to Use

1. **Clone the repository:**
```bash
git clone https://github.com/bokamosho98/MMORPG-Database.git
