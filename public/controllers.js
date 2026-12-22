(() => {
  const input = new JoynexaInput({ targets: document.body }).start();
  const $ = id => document.getElementById(id), status = $("status"), devices = $("devices"), state = $("button-state"), activeCount = $("active-count");
  const names = window.JoynexaInputActions || [];
  let lastPad = null;

  function renderDevices() {
    const pads = input.getControllers();
    status.textContent = pads.length ? pads.length + " mando(s) conectado(s)" : "Esperando conexión";
    devices.replaceChildren();
    if (!pads.length) {
      devices.innerHTML = '<p class="muted">No hay mandos detectados. Conecta uno por USB o Bluetooth y pulsa un botón.</p>';
      return;
    }
    pads.forEach(pad => {
      const item = document.createElement("article"), title = document.createElement("b"), detail = document.createElement("small");
      item.className = "device";
      title.textContent = pad.id || "Mando sin nombre";
      detail.textContent = "Índice " + pad.index + " · " + (pad.mapping === "standard" ? "mapeo estándar" : "mapeo genérico");
      item.append(title, detail);
      devices.append(item);
    });
    lastPad = pads[0]?.index ?? null;
  }

  function renderButtons() {
    const s = input.getState();
    state.replaceChildren();
    let count = 0;
    names.forEach(name => {
      const active = !!s[name];
      if (active) count++;
      const chip = document.createElement("span");
      chip.textContent = name.toUpperCase();
      chip.classList.toggle("active", active);
      state.append(chip);
      document.querySelectorAll('[data-input="' + name + '"]').forEach(b => b.classList.toggle("active", active));
    });
    activeCount.textContent = count + " botones activos";
    $("left-stick").style.transform = "translate(" + ((s.axes?.x || 0) * 28) + "px," + ((s.axes?.y || 0) * 28) + "px)";
    $("right-stick").style.transform = "translate(0px,0px)";
  }

  function resetTouch() {
    document.querySelectorAll("[data-touch].active").forEach(b => b.classList.remove("active"));
  }

  let pending = false;
  function scheduleRender() {
    if (pending) return;
    pending = true;
    requestAnimationFrame(() => { pending = false; renderButtons(); });
  }

  input.addEventListener("inputchange", scheduleRender);
  input.addEventListener("controllerchange", () => { renderDevices(); resetTouch(); });
  $("scan").addEventListener("click", renderDevices);
  $("deadzone").addEventListener("input", e => {
    $("deadzone-value").textContent = Number(e.target.value).toFixed(2);
    input.options.deadzone = Number(e.target.value);
  });
  $("rumble-test").addEventListener("click", () => {
    input.vibrate(180);
    $("rumble-status").textContent = "Vibración enviada al mando compatible.";
  });
  const toggle = $("touch-toggle"), touch = $("touch-controls");
  toggle.addEventListener("change", () => touch.classList.toggle("enabled", toggle.checked));
  document.querySelectorAll("[data-touch]").forEach(button => {
    const name = button.dataset.touch;
    const down = e => { e.preventDefault(); button.classList.add("active"); input._set(name, true, "touch"); };
    const up = () => { button.classList.remove("active"); input._set(name, false, "touch"); };
    button.addEventListener("pointerdown", down);
    button.addEventListener("pointerup", up);
    button.addEventListener("pointercancel", up);
    button.addEventListener("lostpointercapture", up);
  });
  renderDevices();
  window.addEventListener("pagehide", () => input.stop(), { once: true });
})();
