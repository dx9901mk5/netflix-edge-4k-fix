# Netflix Edge 4K Fix

**中文** | [English](#english)

Windows 的 Microsoft Edge 播 Netflix 只剩 540p，而你的方案與設備原本應該能播更高畫質時，可以試這個修復檔。它會清除 Edge 替 `netflix.com` 記住的頁面縮放，讓網站回到預設大小。

**下載：[Fix-Netflix-Edge-Quality.bat](https://github.com/dx9901mk5/netflix-edge-4k-fix/releases/latest/download/Fix-Netflix-Edge-Quality.bat)**

## 先試這個，不用下載

1. 在 Netflix 頁面按 `Ctrl+0`，把縮放改回 100%。
2. 重新整理頁面，再播放。
3. 播約 1 分鐘後按 `Ctrl+Shift+Alt+D`，看實際解析度。

修復檔做的是同一件事，另外會一次處理所有 Edge 使用者設定檔，並完整重開 Edge。

## 起因

一台 RTX 4090 電腦用 Edge 播 Netflix，同一部片只有 540p。查到的情況：

- 540p 時，播放資訊顯示使用 Widevine 軟體 DRM（`com.widevine.alpha.SW_SECURE_DECODE`）。
- 改用全新的 Edge 設定檔播同一部片，就有 1080p，所以問題在平常使用的設定檔。
- 兩者的關鍵差異是頁面縮放：Edge 替 Netflix 記住了約 80%（Beta 版）與 90%（正式版）。無痕視窗也沿用這個縮放，所以一樣是 540p。
- 在測試設定檔反覆切換：沒有縮放時，Netflix 首頁只啟動硬體 DRM（PlayReady SL3000）；縮放小於 100% 時，會多啟動 Widevine。加上、移除、再加上，結果一致。

過程中也懷疑過副螢幕、HEVC 擴充功能與損壞的 DRM 資料，最後都排除了。

## 結果

| 螢幕 | 修復前 | 修復後 |
|---|---|---|
| 主螢幕，2K 超寬（3440x1440），接 RTX 4090 | 540p | **2160p** |
| 副螢幕，1080p，接 Intel 內顯 | 540p | **1080p** |

2160p 是 Netflix 送來的影片解析度，實際顯示仍受螢幕限制：2K 螢幕會把 4K 影片縮小顯示，不會變成 4K 螢幕。

## 哪些影片會受影響

以下是實際使用的觀察，不是 Netflix 公布的規則：

- 一般影集通常不受影響，使用軟體 DRM 時仍可播 1080p。
- 版權限制較嚴的電影（例如院線片）會被強制降到 540p。

所以影集正常、只有電影變成 540p 時，更值得檢查頁面縮放。

## 超寬螢幕（21:9）

要去除黑邊、填滿 21:9 螢幕，請不要用瀏覽器的頁面縮放。Netflix 頁面維持 100%，改用擴充功能 [UltraWideo](https://chromewebstore.google.com/detail/ultrawideo-%E2%80%93-remove-black/bfbnagnphiehemkdgmmficmjfddgfhpl) 放大影片畫面，實際使用可以正常播放，畫質沒有因此降到 540p。

UltraWideo 是第三方擴充功能，與本專案無關。

## 修復檔會做什麼

1. 詢問是否開始，輸入 `Y` 才繼續。
2. 完全關閉 Edge 與 Edge Beta，包含背景程序。**請先儲存網頁上未送出的內容。** 用 Edge 執行的網頁 App（例如 Netflix App）也會關閉，之後要自己重開。
3. 從每個設定檔的 `Preferences` 移除 `netflix.com` 的縮放紀錄，原檔備份為同資料夾的 `Preferences.netflix-backup`。
4. 重新開啟 Edge 與原本的分頁。

不需要系統管理員權限，不連網，也不動書籤、密碼、登入狀態與其他網站的縮放。

要還原時，先完全關閉 Edge，再用備份檔取代 `%LOCALAPPDATA%\Microsoft\Edge\User Data\<設定檔>\Preferences`。備份檔含個人設定，請勿上傳或分享。

## 限制

- 只在一台電腦上確認過播放結果，不保證適用所有 540p 的情況。
- 縮放為什麼會影響 Netflix 選擇的 DRM，還沒有查證。
- 它不會解鎖 4K，也不會破解或繞過 DRM、HDCP。方案、影片、瀏覽器與硬體仍要符合 [Netflix 的 Ultra HD 條件](https://help.netflix.com/en/node/30081)。
- 如果你把 Edge 的「全域預設縮放」設成小於 100%，請到 Edge 設定的「外觀」自行改回，修復檔不會動它。
- 只支援 Edge 與 Edge Beta。

本專案採用 [MIT 授權](LICENSE)，與 Netflix、Microsoft 無關。

---

## English

Try this if Netflix in Microsoft Edge on Windows is stuck at 540p although your plan and hardware should allow more. It clears the page zoom that Edge has saved for `netflix.com`, so the site goes back to the default size.

**Download: [Fix-Netflix-Edge-Quality.bat](https://github.com/dx9901mk5/netflix-edge-4k-fix/releases/latest/download/Fix-Netflix-Edge-Quality.bat)**

### Try this first, no download needed

1. On the Netflix page, press `Ctrl+0` to reset the zoom to 100%.
2. Reload the page and play a title.
3. After about a minute, press `Ctrl+Shift+Alt+D` to see the actual resolution.

The script does the same thing, but for every Edge profile at once, and it fully restarts Edge.

### Cause

On a PC with an RTX 4090, one title played at only 540p in Edge. Findings:

- At 540p, the playback info showed Widevine software DRM (`com.widevine.alpha.SW_SECURE_DECODE`).
- The same title played at 1080p in a brand-new Edge profile, so the problem was in the everyday profile.
- The key difference was page zoom. Edge had saved about 80% (Beta) and 90% (stable) for Netflix. InPrivate windows used the same zoom, so they were stuck at 540p too.
- In a test profile with no saved zoom, the Netflix home page started only hardware DRM (PlayReady SL3000). With zoom below 100%, it started Widevine as well. Adding, removing and re-adding the zoom gave the same result each time.

A second monitor, the HEVC extension and damaged DRM data were also suspected and ruled out.

### Result

| Display | Before | After |
|---|---|---|
| Main, 2K ultrawide (3440x1440), on the RTX 4090 | 540p | **2160p** |
| Second, 1080p, on Intel integrated graphics | 540p | **1080p** |

2160p is the resolution of the stream Netflix sends. A 2K display scales that stream down; it does not become a 4K display.

### Which titles are affected

These are observations from actual use, not published Netflix rules:

- Regular series are usually not affected. They can still play at 1080p with software DRM.
- Films with stricter copyright protection, such as theatrical releases, are forced down to 540p.

So if series look fine and only films drop to 540p, page zoom is worth checking.

### Ultrawide displays (21:9)

To remove black bars and fill a 21:9 screen, do not use the browser's page zoom. Keep the Netflix page at 100% and enlarge the video with the [UltraWideo](https://chromewebstore.google.com/detail/ultrawideo-%E2%80%93-remove-black/bfbnagnphiehemkdgmmficmjfddgfhpl) extension instead. In actual use this plays normally and did not cause a drop to 540p.

UltraWideo is a third-party extension and is not affiliated with this project.

### What the script does

1. Asks first, and continues only if you type `Y`.
2. Fully closes Edge and Edge Beta, including background processes. **Save any unsent text first.** Web apps that run on Edge, such as the Netflix app, close too, and you need to reopen them yourself.
3. Removes the `netflix.com` zoom entry from each profile's `Preferences` file. The original is kept next to it as `Preferences.netflix-backup`.
4. Reopens Edge with your previous tabs.

It needs no administrator rights, makes no network connections, and does not touch bookmarks, passwords, sign-ins or the zoom of other sites.

To undo it, fully close Edge and replace `%LOCALAPPDATA%\Microsoft\Edge\User Data\<profile>\Preferences` with the backup. The backup contains personal settings, so do not upload or share it.

### Limits

- Playback results were confirmed on one PC only. It may not fix every 540p case.
- Why zoom affects the DRM Netflix picks has not been verified.
- It does not unlock 4K, and it does not break or bypass DRM or HDCP. Your plan, the title, browser and hardware must still meet [Netflix's Ultra HD requirements](https://help.netflix.com/en/node/30081).
- If Edge's global default zoom is below 100%, change it yourself under Appearance in Edge settings. The script leaves it alone.
- Edge and Edge Beta only.

Released under the [MIT License](LICENSE). Not affiliated with Netflix or Microsoft.
