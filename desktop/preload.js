const { contextBridge, ipcRenderer } = require('electron');
contextBridge.exposeInMainWorld('mohoDesktop', {
  post: (url, headers, body) => ipcRenderer.invoke('post', { url, headers, body }),
  remind: (at, title, body) => ipcRenderer.invoke('remind', { at, title, body }),
});
