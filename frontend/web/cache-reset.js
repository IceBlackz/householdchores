async function reset() {
  if ("serviceWorker" in navigator) {
    const registrations = await navigator.serviceWorker.getRegistrations();
    await Promise.all(registrations.map((registration) => registration.unregister()));
  }

  if ("caches" in window) {
    const keys = await caches.keys();
    await Promise.all(keys.map((key) => caches.delete(key)));
  }

  localStorage.removeItem("householdchores.webBuildId");
  document.getElementById("status").textContent = "Cache cleared. Opening the newest app...";
  window.location.replace("/?cache-reset=" + Date.now() + "&fresh=1");
}

reset().catch((error) => {
  document.getElementById("status").textContent =
    "Could not clear the cache automatically: " + error;
});
