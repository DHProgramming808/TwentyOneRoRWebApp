import consumer from "@rails/actioncable";

let jwtToken = null;
let subscription = null;
let latestPayload = null;
let countdownTimer = null;

function $(id) { return document.getElementById(id); }

function setToken(token) {
  jwtToken = token;
  $("tokenStatus").textContent = token ? "set" : "none";
}

function authHeaders(json = false) {
  const headers = {};
  if (json) headers["Content-Type"] = "application/json";
  if (jwtToken) headers["Authorization"] = `Bearer ${jwtToken}`;
  return headers;
}

function render(obj) {
  latestPayload = obj;
  $("state").textContent = JSON.stringify(obj, null, 2);
  updateCountdown();
}

function updateCountdown() {
  if (!latestPayload?.payload?.game?.turn_ends_at) {
    $("countdown").textContent = "-";
    return;
  }

  const end = Date.parse(latestPayload.payload.game.turn_ends_at);
  const now = Date.now();
  const sec = Math.max(0, Math.ceil((end - now) / 1000));
  $("countdown").textContent = `${sec}s`;

  if (countdownTimer) clearTimeout(countdownTimer);
  countdownTimer = setTimeout(updateCountdown, 250);
}

async function postJson(path, body) {
  const res = await fetch(path, {
    method: "POST",
    headers: authHeaders(true),
    body: JSON.stringify(body ?? {}),
  });

  const text = await res.text();
  let data;
  try { data = JSON.parse(text); } catch { data = { raw: text }; }

  if (!res.ok) {
    alert(`Error ${res.status}: ${JSON.stringify(data)}`);
    throw new Error(`HTTP ${res.status}`);
  }
  return data;
}

function ensureSubscribed(code) {
  if (subscription) subscription.unsubscribe();

  subscription = consumer.subscriptions.create(
    { channel: "TableChannel", code },
    {
      received(data) {
        // data is { type: "...", payload: {...} }
        render(data);
      }
    }
  );
}

function wire() {
  $("register").onclick = async () => {
    const name = $("name").value.trim();
    const password = $("password").value;

    const data = await postJson("/api/auth/register", { name, password });
    setToken(data.token);
    alert(`Registered as ${data.user?.name ?? name}`);
  };

  $("login").onclick = async () => {
    const name = $("name").value.trim();
    const password = $("password").value;

    const data = await postJson("/api/auth/login", { name, password });
    setToken(data.token);
    alert(`Logged in as ${data.user?.name ?? name}`);
  };

  $("createTable").onclick = async () => {
    const data = await postJson("/api/tables", {});
    $("tableCode").value = data.code;
    alert(`Table created: ${data.code}`);
  };

  $("joinTable").onclick = async () => {
    const code = $("tableCode").value.trim().toUpperCase();
    await postJson("/api/tables/join", { code });
    alert(`Joined ${code}`);
  };

  $("subscribe").onclick = () => {
    const code = $("tableCode").value.trim().toUpperCase();
    ensureSubscribed(code);
    alert(`Subscribed to ${code}`);
  };

  $("claimSeat").onclick = async () => {
    const code = $("tableCode").value.trim().toUpperCase();
    const pos = $("seatPos").value.trim();
    await postJson(`/api/tables/${code}/seats/${pos}/claim`, {});
    alert(`Claimed seat ${pos} (if available)`);
  };

  $("startGame").onclick = async () => {
    const code = $("tableCode").value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/start`, {});
    alert("Game started");
  };

  $("hit").onclick = async () => {
    const code = $("tableCode").value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/action`, { action: "hit" });
  };

  $("stand").onclick = async () => {
    const code = $("tableCode").value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/action`, { action: "stand" });
  };

  $("double").onclick = async () => {
    const code = $("tableCode").value.trim().toUpperCase();
    await postJson(`/api/tables/${code}/action`, { action: "double" });
  };
}

document.addEventListener("DOMContentLoaded", wire);
