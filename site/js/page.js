/* The one movement of this page. A glass runs over the week in the calendar. Each day it covers is read: its events close up, become one block
   as long as the hours of the day, tip over and lie down in the line of the week in the app. The train rides go to the share of days on site.
   Everything follows from one number: at, the place of the glass (1 = over Monday, 5 = over Friday). Without this script the page shows the
   calendar and the finished picture. Events and places are read from the page, places in the app are points of its screen, 440 wide. */
{
  const $ = s => document.querySelector(s), calendar = $('.calendar'), app = $('.app'), hand = $('#hand');
  document.documentElement.classList.add('js');
  const LINE = { x: 20, y: 172.67, unit: 6.196, thick: 22 }, SHARE = 337, RULE = 242.67, GATE = 297, TARGET = 36; // where things stand in the app
  const NAMES = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'];
  const calm = matchMedia('(prefers-reduced-motion: reduce)'), wide = matchMedia('(min-width: 1000px)');
  const clamp = (v, a = 0, b = 1) => Math.min(b, Math.max(a, v)), mix = (a, b, t) => a + (b - a) * t;
  const ramp = (v, a, b) => clamp((v - a) / (b - a)), soft = (v, a, b) => ((v = ramp(v, a, b)), v * v * (3 - 2 * v));
  const make = (html, to) => (to.insertAdjacentHTML('beforeend', html), to.lastElementChild);

  // ---- the glass, with the calendar once more in it, and the layer in which days fly to the app
  const over = make('<div class="over" aria-hidden="true"><div class="glass"><div class="pane"><div class="view"></div></div><div class="rim"></div></div></div>', calendar);
  const glass = over.firstChild, view = glass.querySelector('.view'), fly = make('<div class="fly" aria-hidden="true"></div>', app);
  view.innerHTML = calendar.querySelector('.days').outerHTML;
  const days = [...calendar.querySelectorAll(':scope > .days > .day')].map((el, d) => {
    const events = kind => [...el.querySelectorAll(kind)].map(e => ({ e, hours: e.style.getPropertyValue('--b') - e.style.getPropertyValue('--a') }));
    const work = events('.work'), site = el.matches('.site');
    const slab = make(`<div class="slab ${site ? 'site' : ''}">${'<i></i>'.repeat(work.length)}<b><u>${NAMES[d][0]}</u></b></div>`, fly);
    return { d, el, work, site, slab, whole: slab.lastChild, pieces: slab.querySelectorAll('i'), hours: work.reduce((sum, w) => sum + w.hours, 0),
      rides: events('.way').map(({ e }) => ({ e, el: make('<i class="ride"></i>', fly) })), seen: view.querySelector(`.day:nth-child(${d + 1})`) };
  });
  days.reduce((sum, day) => ((day.before = sum), sum + day.hours), 0);
  const mark = make('<i class="today-mark"></i>', fly);

  // ---- words for a number of days that are read. Name and figures change together, at the moment a day lies in its place
  const sum = n => days[n - 1].before + days[n - 1].hours, figure = n => String(Math.round(sum(n) * 10 + 1e-6) / 10);
  const share = n => days.slice(0, n).filter(day => day.site).length / n, percent = n => Math.round(share(n) * 100) + '%';
  const span = n => (n === 1 ? ['Monday', '12 Oct'] : n < 5 ? [`Mon – ${NAMES[n - 1].slice(0, 3)}`, `12 – ${11 + n} Oct`] : ['This week', '12 – 18 Oct']);
  function tell(n) {
    [$('#span').textContent, $('#dates').textContent, $('#hours').textContent, $('#share').textContent] = [...span(n), figure(n), percent(n)];
    $('#part').style.transform = `scaleX(${share(n)})`;
    $('#rail').style.transform = `scaleX(${clamp(1 - sum(n) / TARGET)})`;
    $('.live').classList.toggle('full', sum(n) >= TARGET);
    mark.hidden = n < 3; // red switches, it never fades
  }

  // ---- the live head has the letters of the device. In another font than San Francisco they get the width that they have in the picture
  for (const e of app.querySelectorAll('[data-wide]')) {
    const css = getComputedStyle(e), size = parseFloat(css.fontSize), end = !!e.closest('.end'), em = v => (parseFloat(v) || 0) / size;
    const more = (e.dataset.wide * app.clientWidth / 440 - e.getBoundingClientRect().width) / size / (e.textContent.length - end);
    e.style.letterSpacing = em(css.letterSpacing) + more + 'em';
    if (end) e.style.marginRight = em(css.marginRight) - more + 'em';
  }

  // ---- places, in points of the app. They change with the window only
  let pt = 1, column = 0, air = 0, first = 0, told = 0, rest = 0;
  function measure() {
    const at = calendar.getBoundingClientRect();
    pt = app.clientWidth / 440;
    const box = e => { const r = e.getBoundingClientRect(); return { x: (r.left - at.left) / pt, y: (r.top - at.top) / pt, w: r.width / pt, h: r.height / pt }; };
    for (const day of days) for (const one of [day, ...day.work, ...day.rides]) one.box = box(one.e ?? one.el);
    [column, first] = [days[0].box.w, days[0].box.x];
    air = parseFloat(getComputedStyle(days[0].work[0].e).right) / pt; // between two days. The edges of the glass stand in the middle of it
    glass.style.width = column * pt + 'px';
    view.style.cssText = `width:${5 * column * pt}px;height:${at.height}px`;
    mark.style.transform = `translate(${(LINE.x + (days[2].before + days[2].hours / 2) * LINE.unit - 5) * pt}px,${(LINE.y + 16.33) * pt}px)`;
  }
  const put = (e, x, y, w, h, turn) => // x, y: its middle
    Object.assign(e.style, { width: w * pt + 'px', height: h * pt + 'px', transform: `translate(${(x - w / 2) * pt}px,${(y - h / 2) * pt}px) rotate(${turn}deg)` });

  // ---- one day at t: 0 = in the calendar, 1 = in the line. dx, dy: from the app to the calendar
  function move(day, t, dx, dy) {
    const side = wide.matches, hour = day.work[0].box.h / day.work[0].hours, long = day.hours * hour, f = ramp(t, 0.34, 1), middle = day.box.x + dx + (column - air) / 2;
    day.seen.style.setProperty('--seen', 1 - ramp(t, 0.1, 0.2) + ramp(t, 0.75, 1));
    day.slab.style.visibility = t > 0.1 ? '' : 'hidden';
    day.slab.style.setProperty('--read', 100 * mix(t * 1.4, 1, ramp(t, 0.2, 0.4)) + '%');
    // its events close up: beside the app they rise to the first one, above it they fall onto the last one
    const last = day.work.at(-1).box, top = side ? day.work[0].box.y : last.y + last.h - long;
    day.work.reduce((y, { box, hours }, i) => {
      day.pieces[i].style.cssText = `top:${mix(box.y - top, y, ramp(t, 0.12, 0.36) ** 2) * pt}px;height:${hours * hour * pt - 1}px;opacity:${f > 0.1 ? 0 : 1}`;
      return y + hours * hour;
    }, 0);
    // now they are one block. Beside the app it rises to the hairline, slides along it into the app and is lifted into its place.
    // Above the app it falls past the figure, tips over and slides to the days before it
    const place = LINE.x + (day.before + day.hours / 2) * LINE.unit, lying = RULE - LINE.thick / 2 - 1, from = top + dy + long / 2;
    const size = soft(f, 0, side ? 0.34 : 0.42), tip = 90 * (side ? soft(f, 0.04, 0.38) : soft(f, 0.52, 0.78));
    const x = side ? mix(middle, place, soft(f, 0.2, 0.86)) : mix(mix(middle, GATE, soft(f, 0, 0.4)), place, soft(f, 0.62, 1));
    const y = side ? mix(mix(from, lying, soft(f, 0, 0.36)), LINE.y, soft(f, 0.8, 1)) : mix(from, LINE.y, ramp(f, 0.08, 0.68) ** 1.5);
    put(day.slab, x, y, mix(column - air, LINE.thick, size), mix(long, day.hours * LINE.unit - 2.5, size), -tip);
    day.whole.style.opacity = ramp(t, 0.33, 0.38);
    day.whole.firstChild.style.cssText = `opacity:${ramp(f, 0.4, 0.7)};transform:rotate(${tip}deg) translateY(.04em)`;
    // the way to work goes to the other figure
    day.rides.forEach(({ box, el }, i) => {
      const go = ramp(t, 0.2, 0.9), start = box.y + box.h / 2 + dy, end = SHARE + i * 11;
      el.style.visibility = go > 0 && go < 1 ? '' : 'hidden';
      if (side) put(el, mix(middle, end, soft(go, 0.25, 0.9)), mix(mix(start, lying, soft(go, 0, 0.4)), LINE.y, ramp(go, 0.85, 1)), 1.67, box.h, -90 * soft(go, 0, 0.4));
      else put(el, mix(middle, end, soft(go, 0, 0.5)), mix(start, LINE.y, go ** 1.6), 1.67, box.h, -90 * soft(go, 0.5, 1));
    });
  }
  function draw(at, all) {
    const x = first + (at - 1) * column - air / 2, a = app.getBoundingClientRect(), c = calendar.getBoundingClientRect();
    glass.style.transform = `translateX(${x * pt}px)`;
    view.style.transform = `translateX(${(first - x) * pt}px)`;
    for (const day of days) {
      const t = clamp(at - day.d);
      if (all || t !== day.t) move(day, (day.t = t), (c.left - a.left) / pt, (c.top - a.top) / pt);
    }
    const read = days.filter(day => day.t > 0.985).length;
    if (read !== told) tell((told = read));
    clearTimeout(rest);
    rest = at < 5 ? app.classList.add('reading') : setTimeout(() => app.classList.remove('reading'), all ? 0 : 500); // the picture says the same
  }

  // ---- the hand. at follows aim like something with weight and stops when it has arrived
  let at = 1, aim = 5, speed = 0, last = 0, held = null, opening = true;
  function step(now) {
    const dt = Math.min(opening ? 0.1 : 0.032, last ? (now - last) / 1000 : 0.016), k = held?.on ? 900 : 170;
    speed = opening ? 2.4 - 1.1 * ramp(at, 4.3, 5) : speed + ((aim - at) * k - speed * 2 * Math.sqrt(k)) * dt;
    at = clamp(at + speed * dt, 1, 5);
    const there = opening ? at >= 5 : Math.abs(aim - at) < 0.002 && Math.abs(speed) < 0.02;
    if (there) [at, speed, opening] = [aim, 0, false];
    draw(at);
    if ((last = there ? 0 : now)) requestAnimationFrame(step);
  }
  function to(place) {
    if (!last) requestAnimationFrame(step), (last = performance.now());
    [opening, aim] = [false, place];
    if (calm.matches && !held?.on) [at, speed] = [place, 0];
    if (place < 5) $('#o-start').checked = true; // an opened number tells of the whole week
    const n = (hand.value = Math.round(place));
    hand.setAttribute('aria-valuetext', `Monday${n > 1 ? ' to ' + NAMES[n - 1] : ''}: ${figure(n)} of ${TARGET} hours, ${percent(n)} on site`);
  }
  const local = e => (e.clientX - calendar.getBoundingClientRect().left) / pt, dayAt = x => clamp((x - first) / column + 0.5, 1, 5);
  calendar.addEventListener('pointerdown', e => {
    if (e.button || !e.isPrimary) return; // a second finger enlarges the page
    const x = local(e), off = x - (first + (at - 0.5) * column), on = Math.abs(off) < column / 2 + 4;
    held = { x, on, off: on ? off : 0, from: aim }; // the glass is taken where it is touched. Beside it, it comes to the finger
    calendar.setPointerCapture(e.pointerId);
    over.classList.toggle('held', on);
  });
  calendar.addEventListener('pointermove', e => {
    if (!held || (!held.on && Math.abs(local(e) - held.x) < 5)) return;
    over.classList.toggle('held', (held.on = true));
    to(dayAt(local(e) - held.off));
  });
  for (const end of ['pointerup', 'pointercancel']) calendar.addEventListener(end, e => {
    const was = held;
    if (was) (held = null), over.classList.remove('held'), to(Math.round(end === 'pointercancel' ? was.from : was.on ? aim : dayAt(local(e)))); // a tap calls the glass, a glass let go falls into the next day
  });
  hand.addEventListener('input', () => to(+hand.value));

  // ---- a number that is touched in the picture opens where it is: without this the browser scrolls to its name below
  app.addEventListener('click', e => e.target.htmlFor && (e.preventDefault(), $('#' + e.target.htmlFor).click()));
  document.addEventListener('change', e => e.target.name === 'open' && e.target.id !== 'o-start' && at < 5 && (to(5), (at = 5)));
  document.addEventListener('click', e => e.detail && e.target.closest('.numbers label') && !wide.matches && app.getBoundingClientRect().top < 0 && app.scrollIntoView()); // not with the keys: the focus stays in sight

  // ---- it plays once by itself, so that everybody has seen it: not when motion is unwanted or the reader is elsewhere on the page
  if (calm.matches || scrollY > 200 || location.hash) (at = 5), (opening = false);
  else setTimeout(() => opening && !last && requestAnimationFrame(step), 250);
  const fit = () => (measure(), draw(at, true));
  for (const part of [app, calendar]) new ResizeObserver(fit).observe(part);
  fit();
}
