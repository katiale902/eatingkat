"use strict";

const paths = {
  today: '<rect x="3" y="5" width="18" height="16" rx="3"/><path d="M7 3v4m10-4v4M3 10h18m-12 5h2m3 0h2"/>',
  meals: '<path d="M5 3v6a3 3 0 0 0 6 0V3M8 3v18m12-18c-3 1-5 4-5 8v2h5m0-10v18"/>',
  symptoms: '<path d="M20.8 5.7a4.6 4.6 0 0 0-6.5 0L12 8l-2.3-2.3a4.6 4.6 0 0 0-6.5 6.5l8.8 8.6 8.8-8.6a4.6 4.6 0 0 0 0-6.5Z"/><path d="M3 12h5l2-3 2 6 2-3h7"/>',
  nutrition: '<path d="M20 4c-8 0-14 2-14 9a5 5 0 0 0 5 5c7 0 9-6 9-14ZM4 20l10-10"/>',
  insights: '<path d="M4 4v16h16M8 15l4-4 3 2 5-6"/><path d="M16 7h4v4"/>',
  heart: '<path d="M20.8 5.7a4.6 4.6 0 0 0-6.5 0L12 8l-2.3-2.3a4.6 4.6 0 0 0-6.5 6.5l8.8 8.6 8.8-8.6a4.6 4.6 0 0 0 0-6.5Z"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  arrow: '<path d="M4 12h15m-6-6 6 6-6 6"/>'
};
const screens = {today: "Today", meals: "Meals", symptoms: "Symptoms", nutrition: "Nutrition", insights: "Insights"};
const foods = {
  oats: {name: "Oats", grams: 40, protein: 5, fiber: 4, iron: 1.7},
  blueberries: {name: "Blueberries", grams: 75, protein: .5, fiber: 2, iron: .2},
  yogurt: {name: "Plain yogurt", grams: 120, protein: 10, fiber: 0, iron: .1},
  rice: {name: "Brown rice", grams: 125, protein: 3, fiber: 2, iron: .7},
  tofu: {name: "Tofu", grams: 100, protein: 12, fiber: 1, iron: 2.7},
  spinach: {name: "Spinach", grams: 30, protein: 1, fiber: 1, iron: .8},
  chickpeas: {name: "Chickpeas", grams: 80, protein: 7, fiber: 6, iron: 2.3}
};
const sampleDays = ["Dec 8", "Dec 7", "Dec 6", "Dec 5", "Dec 4", "Dec 3", "Dec 2"];
const sampleMeals = [
  {id: 1, day: 0, time: "08:30", name: "Blueberry oat bowl", ingredients: ["oats", "blueberries", "yogurt"]},
  {id: 2, day: 0, time: "12:20", name: "Tofu & greens bowl", ingredients: ["tofu", "rice", "spinach"]},
  {id: 3, day: 1, time: "08:15", name: "Yogurt with blueberries", ingredients: ["yogurt", "blueberries"]},
  {id: 4, day: 1, time: "12:30", name: "Chickpea rice bowl", ingredients: ["chickpeas", "rice"]},
  {id: 5, day: 3, time: "11:45", name: "Tofu rice bowl", ingredients: ["tofu", "rice"]},
  {id: 6, day: 4, time: "13:00", name: "Chickpea & spinach bowl", ingredients: ["chickpeas", "spinach"]},
  {id: 7, day: 6, time: "09:20", name: "Blueberry yogurt bowl", ingredients: ["blueberries", "yogurt"]}
];
const sampleSymptoms = [
  {id: 8, day: 0, time: "10:05", name: "Bloating", severity: "Mild", duration: "30 min"},
  {id: 9, day: 1, time: "15:00", name: "Symptom-free check-in", severity: "", duration: ""},
  {id: 10, day: 3, time: "13:15", name: "Stomach discomfort", severity: "Moderate", duration: "45 min"},
  {id: 11, day: 6, time: "10:25", name: "Bloating", severity: "Mild", duration: "20 min"}
];

const navigation = document.querySelector("#navigation");
const screen = document.querySelector("#screen");
const sheet = document.querySelector("#sheet");
const status = document.querySelector("#status");
const escapeHTML = (value) => String(value).replace(/[&<>"']/g, (character) => ({
  "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
})[character]);
const icon = (name) => '<svg class="icon" viewBox="0 0 24 24" aria-hidden="true">' + paths[name] + '</svg>';
const button = (action, label, variant = "", symbol = "") =>
  '<button type="button" class="button ' + variant + '" data-action="' + action + '">' +
  (symbol ? icon(symbol) : "") + label + '</button>';
const pageHead = (title, subtitle, action = "", eyebrow = "") =>
  '<header class="page-head"><div>' + (eyebrow ? '<p class="eyebrow">' + eyebrow + '</p>' : "") +
  '<h1 tabindex="-1">' + title + '</h1>' + (subtitle ? '<p class="muted">' + subtitle + '</p>' : "") +
  '</div>' + action + '</header>';
const card = (title, body, action = "") =>
  '<section class="card"><header class="section-head"><h2>' + title + '</h2>' + action + '</header>' + body + '</section>';
const linkTo = (route, label) => '<a class="text-button" href="#' + route + '">' + label + '</a>';
const empty = (text) => '<p class="empty">' + text + '</p>';
const masterLogo = "../assets/brand/eating-kat-master.png";

let state;
let opener;
let toastTimer;
function resetDiary() {
  state = {meals: sampleMeals.slice(), symptoms: sampleSymptoms.slice(), nextId: 12,
    mealFilter: "history", symptomFilter: "history", nutritionDay: "0", insightRange: "7"};
}
resetDiary();

function route() {
  const value = location.hash.slice(1);
  return Object.hasOwn(screens, value) ? value : "today";
}
function timeLabel(time) {
  const [hour, minute] = time.split(":");
  return (Number(hour) % 12 || 12) + ":" + minute + (Number(hour) < 12 ? " AM" : " PM");
}
function sorted(entries) {
  return entries.slice().sort((a, b) => a.day - b.day || b.time.localeCompare(a.time));
}
function segments(key, options, label) {
  return '<div class="segments" role="group" aria-label="' + label + '">' + options.map(([value, text]) =>
    '<button class="segment" type="button" data-key="' + key + '" data-value="' + value + '" aria-pressed="' +
    (state[key] === value) + '">' + text + '</button>').join("") + '</div>';
}
function entriesList(entries, kind, withEdit = true) {
  if (!entries.length) return empty(kind === "meals" ? "No meals logged yet." : "No check-ins here yet.");
  return '<ul class="rows">' + entries.map((entry) => {
    const info = kind === "meals"
      ? entry.ingredients.map((key) => foods[key].name).join(", ")
      : [entry.severity, entry.duration].filter(Boolean).join(" · ");
    const title = escapeHTML(entry.name);
    return '<li class="row"><div class="row-copy"><span class="tile">' + icon(kind) +
      '</span><div><h3>' + title + '</h3><small>' + sampleDays[entry.day] + ' · ' +
      timeLabel(entry.time) + (info ? ' · ' + escapeHTML(info) : '') + '</small></div></div>' +
      (withEdit ? '<button type="button" class="text-button" data-action="edit-' + kind +
      '" data-entry="' + entry.id + '" aria-label="Edit ' + title + '">Edit</button>' : '') + '</li>';
  }).join("") + '</ul>';
}
function overview() {
  const meals = sorted(state.meals.filter((entry) => entry.day === 0));
  const symptoms = sorted(state.symptoms.filter((entry) => entry.day === 0));
  return pageHead("Today", "", "", "Tuesday · December 8") +
    '<section class="hero"><div><h2>Eat. Notice.<br>Understand.</h2><p>A food diary for noticing how you feel.</p><div class="actions">' +
    button("log-meals", "Log meal", "", "plus") + button("log-symptoms", "Check in", "secondary", "plus") +
    '</div></div><img width="1536" height="1024" src="' + masterLogo + '" alt="Eating Kat tuxedo-cat logo with cherry blossoms"></section>' +
    '<div class="grid"><div class="stack">' + card("Today’s meals", entriesList(meals, "meals", false), linkTo("meals", "View meals")) +
    card("How you felt", entriesList(symptoms, "symptoms", false), linkTo("symptoms", "View check-ins")) +
    '</div><div class="stack">' + card("Day at a glance",
      '<dl class="stats"><div><dt>Meals logged</dt><dd>' + meals.length + '</dd></div><div><dt>Symptom check-ins</dt><dd>' +
      symptoms.length + '</dd></div></dl>') + card("Nutrition estimates",
      '<p class="muted">Explore protein, fiber, and iron from the ingredients you log.</p>' + linkTo("nutrition", "View estimates")) + '</div></div>';
}
function diary(kind) {
  const isMeal = kind === "meals";
  const key = isMeal ? "mealFilter" : "symptomFilter";
  const filter = state[key];
  const entries = state[kind].filter((entry) =>
    filter === "history" || (filter === "today" && entry.day === 0) || (filter === "clear" && !entry.severity));
  const filters = [["history", "All entries"], ["today", "Today"]];
  if (!isMeal) filters.push(["clear", "Symptom-free"]);
  return pageHead(screens[kind], isMeal ? "" : "Record symptoms or check in when you feel well.",
    button("log-" + kind, isMeal ? "Log meal" : "Check in", "", "plus")) +
    segments(key, filters, kind + " filter") +
    card(isMeal ? "Meal log" : "Check-ins", entriesList(sorted(entries), kind)) +
    (isMeal ? "" :
      '<p class="notice urgent">Call your local emergency number for trouble breathing, throat swelling, or fainting.</p>');
}
function nutrition() {
  const day = Number(state.nutritionDay);
  const meals = state.meals.filter((entry) => entry.day === day);
  const portions = meals.flatMap((entry) => entry.ingredients.map((key) => foods[key]));
  const nutrients = [["protein", "Protein", "g"], ["fiber", "Fiber", "g"], ["iron", "Dietary iron", "mg"]];
  const totalRows = nutrients.map(([key, label, unit]) => {
    const total = portions.reduce((sum, food) => sum + food[key], 0).toLocaleString("en-US", {maximumFractionDigits: 1});
    return '<div><dt>' + label + '</dt><dd>' + total + ' ' + unit + '</dd></div>';
  }).join("");
  const portionRows = portions.map((food) => '<li class="row"><span>' + food.name + '</span><strong>' +
    food.grams + ' g</strong></li>').join("");
  return pageHead("Nutrition", "") +
    segments("nutritionDay", [["0", "Today"], ["1", "Yesterday"], ["2", "Dec 6"]], "Nutrition day") +
    '<div class="grid">' + card("Estimated totals", portions.length ? '<dl class="stats">' + totalRows + '</dl>' :
      empty("Log a meal on this date to see estimates.")) +
    card("Portions counted", portions.length ? '<ul class="rows">' + portionRows + '</ul>' : empty("No portions logged.")) +
    '</div><p class="notice">This demo uses sample nutrition values. The iron estimate is for the food you logged. Blood iron is measured separately.</p>';
}
function insights() {
  const range = Number(state.insightRange);
  const meals = state.meals.filter((meal) => meal.day < range);
  const symptoms = state.symptoms.filter((entry) => entry.day < range && entry.severity);
  const minutes = (time) => Number(time.slice(0, 2)) * 60 + Number(time.slice(3));
  const matches = meals.filter((meal) => symptoms.some((event) => {
    const elapsed = (meal.day - event.day) * 1440 + minutes(event.time) - minutes(meal.time);
    return elapsed > 0 && elapsed <= 120;
  })).length;
  const clearCount = state.symptoms.filter((entry) => entry.day < range && !entry.severity).length;
  return pageHead("Insights", "") +
    segments("insightRange", [["3", "Last 3 days"], ["7", "Last 7 days"]], "Insights window") +
    '<div class="grid">' + card("Meal timing", meals.length ?
      '<p><strong>' + matches + ' of ' + meals.length + ' meals</strong> were followed by a logged symptom within 2 hours.</p>' +
      '<progress class="meter" aria-label="Meals followed by a symptom within 2 hours" value="' + matches + '" max="' +
      meals.length + '">' + matches + ' of ' + meals.length + '</progress>' : empty("No meals in this time window.")) +
    card("Check-ins logged", '<dl class="stats"><div><dt>Symptom entries</dt><dd>' + symptoms.length +
      '</dd></div><div><dt>Symptom-free entries</dt><dd>' + clearCount + '</dd></div></dl>') +
    '</div><p class="notice">Timing alone cannot tell you what caused a symptom. Missed check-ins, sleep, activity, and other meals can affect what you see.</p>';
}

const renderers = {today: overview, meals: () => diary("meals"), symptoms: () => diary("symptoms"), nutrition, insights};
function render({focus = false} = {}) {
  const active = route();
  for (const link of navigation.querySelectorAll("a")) {
    if (link.hash === "#" + active) link.setAttribute("aria-current", "page");
    else link.removeAttribute("aria-current");
  }
  screen.innerHTML = '<div class="screen">' + renderers[active]() + '</div>';
  document.title = screens[active] + " · Eating Kat preview";
  if (focus) {
    window.scrollTo(0, 0);
    screen.querySelector("h1").focus({preventScroll: true});
  }
}
function announce(message) {
  status.textContent = message;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => { status.textContent = ""; }, 4200);
}
const options = (list, selected) => list.map(([value, label]) =>
  '<option value="' + value + '"' + (String(selected) === String(value) ? " selected" : "") + '>' + label + '</option>').join("");
function openEntry(kind, entry, trigger) {
  const meal = kind === "meals";
  const label = meal ? "meal" : "check-in";
  const title = entry ? "Edit " + label : meal ? "Log meal" : "Check in";
  const values = entry || {day: 0, time: "12:00", name: "", severity: "Mild", duration: "", ingredients: []};
  opener = {action: trigger.dataset.action, id: trigger.dataset.entry};
  sheet.innerHTML = '<h2 id="sheet-title">' + title + '</h2>' +
    '<form><label class="field">Date<select name="day">' +
    options(sampleDays.map((date, index) => [index, index === 0 ? "Today · " + date : date]), values.day) +
    '</select></label><label class="field">Time<input name="time" type="time" required value="' + values.time + '"></label>' +
    (meal ? '<label class="field">Meal name<input name="name" maxlength="80" required value="' + escapeHTML(values.name) + '"></label>' +
      '<fieldset><legend>Confirm ingredients and sample portions</legend>' + Object.entries(foods).map(([key, food]) =>
        '<label><input type="checkbox" name="ingredient" value="' + key + '"' +
        (values.ingredients.includes(key) ? " checked" : "") + '>' + food.name + ' · ' + food.grams + ' g</label>').join("") +
      '</fieldset>' : '<label class="field">Check-in type<select name="type">' +
      options([["symptom", "I had a symptom"], ["clear", "No symptoms"]], entry && !entry.severity ? "clear" : "symptom") +
      '</select></label><div class="stack" id="symptom-fields">' +
      '<label class="field">Symptom<input name="name" maxlength="80" value="' + escapeHTML(values.severity ? values.name : "") + '"></label>' +
      '<label class="field">Severity<select name="severity">' +
      options([["Mild", "Mild"], ["Moderate", "Moderate"], ["Severe", "Severe"]], values.severity) +
      '</select></label><label class="field">Duration (optional)<input name="duration" maxlength="30" value="' +
      escapeHTML(values.duration) + '" placeholder="e.g. 30 min"></label></div>') +
    '<p class="form-error" id="form-error" role="alert"></p><div class="actions">' +
    button("cancel", "Cancel", "secondary") + '<button class="button" type="submit">Save ' + label + '</button></div></form>';
  const form = sheet.querySelector("form");
  const name = form.elements.namedItem("name");
  if (!meal) {
    const type = form.elements.namedItem("type");
    const fields = form.querySelector("#symptom-fields");
    const syncFields = () => {
      fields.hidden = type.value === "clear";
      name.required = !fields.hidden;
      for (const field of fields.querySelectorAll("input, select")) field.disabled = fields.hidden;
    };
    type.addEventListener("change", syncFields);
    syncFields();
  }
  form.addEventListener("input", () => { form.querySelector("#form-error").textContent = ""; });
  form.addEventListener("submit", (event) => {
    event.preventDefault();
    const data = new FormData(form);
    const isClear = data.get("type") === "clear";
    const title = isClear ? "Symptom-free check-in" : data.get("name").trim();
    const ingredients = data.getAll("ingredient");
    const error = form.querySelector("#form-error");
    if (!title || (meal && !ingredients.length)) {
      error.textContent = title ? "Select at least one ingredient." : meal ? "Enter a meal name." : "Enter a symptom.";
      (title ? form.querySelector('[name="ingredient"]') : name).focus();
      return;
    }
    const saved = {id: entry?.id ?? state.nextId++, day: Number(data.get("day")), time: data.get("time"), name: title,
      ...(meal ? {ingredients} : {severity: isClear ? "" : data.get("severity"), duration: isClear ? "" : data.get("duration").trim()})};
    if (entry) state[kind] = state[kind].map((item) => item.id === entry.id ? saved : item);
    else state[kind].push(saved);
    if (route() === kind) state[meal ? "mealFilter" : "symptomFilter"] = "history";
    render();
    sheet.close();
    announce(meal ? "Meal saved." : "Check-in saved.");
  });
  sheet.showModal();
  form.elements.namedItem("day").focus();
}

document.querySelector(".brand-mark").innerHTML = icon("heart");
navigation.innerHTML = Object.entries(screens).map(([key, label]) =>
  '<a class="nav-link" href="#' + key + '">' + icon(key) + '<span>' + label + '</span></a>').join("");
document.querySelector(".skip").addEventListener("click", (event) => {
  event.preventDefault();
  document.querySelector("#content").focus();
});
window.addEventListener("hashchange", () => {
  if (sheet.open) sheet.close();
  render({focus: true});
});
document.querySelector("#reset").addEventListener("click", () => {
  resetDiary();
  render();
  announce("Sample entries restored.");
});
screen.addEventListener("click", (event) => {
  const trigger = event.target.closest("button");
  if (!trigger) return;
  const {key, value, action, entry} = trigger.dataset;
  if (key) {
    state[key] = value;
    render();
    screen.querySelector('[data-key="' + key + '"][data-value="' + value + '"]').focus();
  }
  if (action) {
    const kind = action.split("-")[1];
    openEntry(kind, state[kind].find((item) => item.id === Number(entry)), trigger);
  }
});
sheet.addEventListener("click", (event) => {
  if (event.target.closest('[data-action="cancel"]')) sheet.close();
});
sheet.addEventListener("close", () => {
  const target = [...screen.querySelectorAll("[data-action]")].find((item) =>
    item.dataset.action === opener.action && item.dataset.entry === opener.id);
  (target ?? screen.querySelector("h1")).focus({preventScroll: true});
});
render();
