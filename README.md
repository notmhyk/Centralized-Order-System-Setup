# Centralized Order Viewer (Playwright-Managed Firefox Edition)

An isolated version of the **Grab Merchant Order Monitor** running on **Playwright-managed Firefox**, managing **35 independently isolated store browser contexts** with dedicated session persistence.

---

## 1. Architecture Highlights

| Feature | Details |
| :--- | :--- |
| **Browser Engine** | **Playwright-Managed Firefox** (Bundled & isolated from everyday browser) |
| **Port** | `8767` (Completely Isolated) |
| **Window Layout** | **2 Windows on Screen**: Dashboard (Left, 38%) and Stores Browser (Right, 62%) |
| **Store Contexts** | **35 Isolated BrowserContexts** with independent cookies, localStorage & session files |
| **Session Persistence** | Saved per store in `sessions/store_01.json` ... `sessions/store_35.json` |
| **Manager Account** | Preserved in isolated context (`sessions/manager.json`) |

---

## 2. How to Run

1. Double-click [`start.bat`](file:///C:/Users/ADMIN%20MHYK/Desktop/Grab_Order_Viewer_Kitchen_PC%20-%20Copy/start.bat).
2. The application automatically starts the backend and loads up the **2 windows side-by-side**:
   - **Left Window (38% width)**: Centralized Order Dashboard (`http://127.0.0.1:8767`)
   - **Right Window (62% width)**: ONE browser window containing all **35 isolated store tabs** (`Store 01` to `Store 35`)
3. In the 35 Store Tabs:
   - Each tab runs in its own isolated container (`Store 01` ... `Store 35`) with dedicated cookies and local storage.
   - Log into any store independently — logging into Store 1 never affects Store 2.
   - All logins and sessions are preserved automatically across restarts.
4. When incoming orders arrive:
   - Loud Grab ringtone sounds immediately and order tickets appear on the dashboard.
   - Order alerts and store status synchronize in real time.

