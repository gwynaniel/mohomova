const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('mohoDesktop', {
  claude: (key, body) => ipcRenderer.invoke('claude', { key, body }),
  remind: (at, title, body) => ipcRenderer.invoke('remind', { at, title, body }),
});
