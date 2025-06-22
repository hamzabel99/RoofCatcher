const residences = [
  "Evry‑Courcouronnes",
  "Gif‑sur‑Yvette",
  "Massy",
  "Palaiseau",
  "Colombes",
  "Courbevoie",
  "Gennevilliers",
  "La Garenne‑Colombes",
  "Meudon",
  "Nanterre",
  "Neuilly‑sur‑Seine",
  "Suresnes",
  "Paris (19e)",
  "Aubervilliers",
  "Montreuil",
  "Neuilly‑Plaisance",
  "Noisy‑le‑Grand",
  "Noisy‑le‑Sec",
  "Pierrefitte‑sur‑Seine",
  "Saint‑Denis",
  "Villetaneuse",
  "Bezons",
  "Cergy",
  "Cergy‑Pontoise",
  "Eaubonne",
  "Alfortville",
  "Bonneuil‑sur‑Marne",
  "Cachan",
  "Charenton‑le‑Pont",
  "Créteil",
  "Ivry‑sur‑Seine",
  "Le Kremlin‑Bicêtre",
  "Saint‑Mandé",
  "Valenton",
  "Villejuif",
  "Vincennes"
];


const select = document.getElementById("residenceSelect");
const container = document.getElementById("selectedContainer");
const form = document.getElementById("registrationForm");
const spinner = document.getElementById("spinner");
const msg = document.getElementById("responseMessage");
let choix = [];

residences.sort().forEach(r => {
  const o = document.createElement("option");
  o.value = r;
  o.textContent = r;
  select.appendChild(o);
});

select.addEventListener("change", () => {
  const val = select.value;
  if (val && !choix.includes(val)) {
    choix.push(val);
    const b = document.createElement("span");
    b.className = "bubble";
    b.innerHTML = `${val} <span class="remove">&times;</span>`;
    b.querySelector(".remove").onclick = () => {
      choix = choix.filter(c => c !== val);
      container.removeChild(b);
    };
    container.appendChild(b);
  }
  select.value = "";
});

form.addEventListener("submit", async e => {
  e.preventDefault();
  spinner.hidden = false;
  msg.textContent = "";

  try {
    const res = await fetch("http://RoofCatcherLB-178941951.eu-north-1.elb.amazonaws.com/register", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        email: form.email.value,
        preferences: choix
      })
    });

    const data = await res.json();
    spinner.hidden = true;

    if (res.ok) {
      msg.textContent = data.message;
      msg.className = "message success";
      choix = [];
      container.innerHTML = "";
    } else {
      msg.textContent = data.detail || "Erreur";
      msg.className = "message error";
    }
  } catch (err) {
    spinner.hidden = true;
    msg.textContent = "Impossible de contacter l’API.";
    msg.className = "message error";
  }
});
