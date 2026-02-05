import { createConsumer } from "@rails/actioncable";

let jwtToken = null;
let subscription = null;
let latestPayload = null;
let countdownTimer = null;

function $(id) { return document.getElementById(id); }

function requireEl(id) {
  const el = $(id);
  if (!el) {
    console.error(`[play] Missing element with id="${id}"`);
    throw new Error(`Missing element: ${id}`);
  }
  return el;
}

function setToken(token) {
  jwtToken = token;
  requireEl("tokenStatus").textContent = token ? "set" : "none";
}

function authHeaders(json = false) {
  const headers = {};
  if (json) headers["Content-Type"] = "application/json";
  if (jwtToken) headers["Authorization"] = `Bearer ${jwtToken}`;
  return headers;
}

async function postJson(path, body) {
  console.log("[play] POST", path, body);

  const res = await fetch(path, {
    method: "POST",
    headers: authHeaders(true),
    body: JSON.stringify(body ?? {}),
  });

  const text = await res.text();
  let data;
  try { data = JSON.parse(text); } catch { data = { raw: text }; }

  if (!res.ok) {
    console.error("[play] error", res.status, data);
    alert(`Error ${res.status}: ${JSON.stringify(data)}`);
    throw new Error(`HTTP ${res.status}`);
  }

  return data;
}

function render(wsMessage) {
  // wsMessage is { type: "...", payload: {...} }
  latestPayload = wsMessage;
  requireEl("state").textContent = JSON.stringify(wsMessage, null, 2);
  updateCountdown();
}

function updateCountdown() {
  const turnEndsAt = latestPayload?.payload?.game?.turn_ends_at;
  if (!turnEndsAt) {
    requireEl("countdown").textContent = "-";
    return;
  }

  const end = Date.parse(turnEndsAt);
  const sec = Math.max(0, Math.ceil((end - Date.now()) / 1000));
  requireEl("countdown").textContent = `${sec}s`;

  if (countdownTimer) clearTimeout(countdownTimer);
  countdownTimer = setTimeout(updateCountdown, 250);
}

function ensureSubscribed(code) {
  const consumer = createConsumer("/cable");

  if (subscription) subscription.unsubscribe();

  subscription = consumer.subscriptions.create(
    { channel: "TableChannel", code },
    {
      received(data) {
        console.log("[play] ws received", data);
        render(data);
      }
    }
  );
}

function wire() {
  console.log("[play] wiring UI...");

  const nameEl = requireEl("name");
  const passEl = requireEl("password");
  const codeEl = requireEl("tableCode");
  const seatEl = requireEl("seatPos");

  requireEl("register").onclick = async () => {
    const name = nameEl.value.trim();
    const password = passEl.value;
    const data = await postJson("/api/auth/register", { name, password });
    setToken(data.token);
    alert(`Registered as ${data.user?.name ?? name}`);
  };

  requireEl("login").onclick = async () => {
    const name = nameEl.value.trim();
    const password = passEl.value;
    const data = await postJson("/api/auth/login", { name, password });
    setToken(data.token);
    alert(`Logged in as ${data.user?.name ?? name}`);
  };

  requireEl("createTable").onclick = async () => {
    const data = await postJson("/api/tables", {});
    codeEl.value = data.code;
    alert(`Table created: ${data.code}`);
  };

  requireEl("joinTable").onclick = async () => {
    const code = codeEl.value.trim().toUpperCase();
    await postJson("/api/tables/join", { code });
    alert(`Joined ${code}`);
  };

  requireEl("subscribe").onclick = () => {
    const code = codeEl.value.trim().toUpperCase();
    ensureSubscribed(code);
    alert(`Subscribed to ${code}`);
  };

  requireEl("claimSeat").onclick = async () => {
    const code = codeEl.value.trim().toUpperCase();
    const pos = seatEl.value.trim();
    await postJson(`/api/tables/${code}/seats/${pos}/claim`, {});
  };

  requireEl("startGame").onclick = async () => {
    const code = codeEl.value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/start`, {});
  };

  requireEl("hit").onclick = async () => {
    const code = codeEl.value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/action`, { action: "hit" });
  };

  requireEl("stand").onclick = async () => {
    const code = codeEl.value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/action`, { action: "stand" });
  };

  requireEl("double").onclick = async () => {
    const code = codeEl.value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/action`, { action: "double" });
  };

  console.log("[play] UI wired.");
}

document.addEventListener("DOMContentLoaded", wire);
