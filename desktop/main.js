// Мохомова для Windows: вікно з застосунком і безпечний виклик Claude API з головного процесу.
const { app, BrowserWindow, Menu, shell, ipcMain, Notification } = require('electron');
const path = require('path');

let win;
function create() {
  win = new BrowserWindow({
    width: 1100, height: 880, minWidth: 420, minHeight: 600,
    backgroundColor: '#16210e', title: 'Мохомова', autoHideMenuBar: true,
    icon: path.join(__dirname, 'icon.png'),
    webPreferences: { preload: path.join(__dirname, 'preload.js'), contextIsolation: true, sandbox: true },
  });
  win.loadFile(path.join(__dirname, 'www', 'index.html'));
  // зовнішні посилання — у браузері
  win.webContents.setWindowOpenHandler(({ url }) => {
    if (url.startsWith('https://')) shell.openExternal(url);
    return { action: 'deny' };
  });
  win.webContents.on('will-navigate', (e, url) => {
    if (!url.startsWith('file://')) { e.preventDefault(); if (url.startsWith('https://')) shell.openExternal(url); }
  });
}

// Запит до Claude API робить головний процес (без обмежень CORS у вікні).
ipcMain.handle('claude', async (_e, { key, body }) => {
  try {
    const r = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-api-key': key, 'anthropic-version': '2023-06-01' },
      body: JSON.stringify(body),
    });
    const text = await r.text();
    return { status: r.status, text };
  } catch (err) {
    return { status: 0, text: String(err) };
  }
});

// Нагадування про стрік, поки застосунок відкритий або згорнутий.
let remindTimer = null;
ipcMain.handle('remind', (_e, { at, title, body }) => {
  clearTimeout(remindTimer);
  const ms = at - Date.now();
  if (ms > 0 && ms < 48 * 3600e3) {
    remindTimer = setTimeout(() => { if (Notification.isSupported()) new Notification({ title, body }).show(); }, ms);
  }
  return true;
});

Menu.setApplicationMenu(null);
app.setAppUserModelId('ua.astrodwarf.mohomova');
app.whenReady().then(create);
app.on('window-all-closed', () => app.quit());
