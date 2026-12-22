let deferredPrompt;
const installButton = document.getElementById('installButton');

window.addEventListener('beforeinstallprompt', (event) => {
  event.preventDefault();
  deferredPrompt = event;
  installButton.hidden = false;
});

installButton.addEventListener('click', async () => {
  if (!deferredPrompt) return;
  deferredPrompt.prompt();
  await deferredPrompt.userChoice;
  deferredPrompt = null;
  installButton.hidden = true;
});

const configuredBackend = window.HOUSEHOLDCHORES_CONFIG?.backendUrl;
const isLocalDev =
  window.location.port === '9011' &&
  ['localhost', '127.0.0.1', '[::1]'].includes(window.location.hostname);
const defaultBackend = isLocalDev
  ? `${window.location.protocol}//${window.location.hostname}:9010`
  : window.location.origin;
document.getElementById('backendUrl').textContent = configuredBackend || defaultBackend;

document.getElementById('connectButton').href =
  'householdchores://connect?server=' + encodeURIComponent(configuredBackend || defaultBackend);
