const A = '../../assets/';
const art = A + 'art/products_3d/';
const shirt = A + 'generated/white_shirt_coffee.png';
let page = 'home', picked = null, stage = 0, actionReady = false, taps = 0;
const stock = {glycerin: 2, liquid_soap: 4, baking_soda: 5};
const products = [['glycerin', 'Gliserin'], ['liquid_soap', 'Sıvı sabun'], ['baking_soda', 'Karbonat']];
let toastTimer;
const currentProduct = () => stage === 0 ? 'glycerin' : 'liquid_soap';
function top(back = false) {
  return `<header class="topbar">${back ? '<button class="back" aria-label="Ana ekrana dön" onclick="go(\'home\')">‹ Geri</button>' : '<div class="brand">Little <b>Laundry</b></div>'}<div class="stats"><span class="stat" aria-label="4 can">♥ 4</span><span class="stat" aria-label="62 altın">◈ 62</span></div></header>`;
}
function nav(active = 'home') {
  return `<nav class="nav" aria-label="Ana gezinme">${[['home', '⌂', 'Ana'], ['care', '✦', 'Sipariş'], ['book', '▤', 'Kitap'], ['closet', '▥', 'Dolap']].map(([id, icon, name]) => `<button class="${active === id ? 'active' : ''}" ${active === id ? 'aria-current="page"' : ''} onclick="go('${id}')"><b>${icon}</b>${name}</button>`).join('')}</nav>`;
}
function progress(n) {
  return `<div class="progress" aria-label="Siparişin ${n}. aşaması">${Array.from({length: 8}, (_, i) => `<i class="${i < n ? 'on' : ''}"></i>`).join('')}<small>${n}/8</small></div>`;
}
function render() {
  let html = '';
  if (page === 'home') {
    html = `<section class="screen">${top()}<div class="card home-hero"><div class="eyebrow">Elif’in siparişi</div><h2>Biraz özen,<br>tertemiz bir gün.</h2><p>Pamuk gömlek · kurumuş kahve</p><span class="step-tag">Leke bakımı · ${stage + 1} / 2</span><img class="garment" src="${shirt}" alt="Kahve lekeli beyaz gömlek"><button class="primary" onclick="go('care')">Devam et →</button></div><div class="minirow"><div class="card mini"><strong>◷ Makine boş</strong><span>Yeni yük için hazır</span></div><div class="card mini"><strong>Gliserin · ${stock.glycerin} doz</strong><span>Bakım rafında</span></div></div>${nav('home')}</section>`;
  } else if (page === 'care') {
    const title = actionReady ? (stage === 0 ? 'Lekeyi yumuşat' : 'Hafifçe tamponla') : (stage === 0 ? 'Gliserin kullan' : 'Sıvı sabun kullan');
    const instruction = actionReady ? (stage === 0 ? 'Gliserini lekeye yedirdin. Şimdi bakım adımını tamamla.' : 'Ovma; bastır ve kaldır. Üç nazik uygulama yeterli.') : (stage === 0 ? 'Kurumuş kahveyi yumuşatır. Sıcak su kullanma.' : 'Yumuşayan lekeye uygula. Sonra nazikçe tamponla.');
    const label = actionReady ? (stage === 0 ? '10 dk yumuşat' : `Tamponla · ${taps} / 3`) : 'Ürünü seç';
    html = `<section class="screen">${top(true)}${progress(2)}<div class="card taskbar"><div class="orb">✋</div><div class="task-copy"><strong>Pamuk gömlek</strong><span>Kumaş tanındı · kurumuş kahve</span></div></div><div class="card scene"><div class="garment-focus"><img class="garment" src="${shirt}" alt="Kahve lekeli pamuk gömlek"><div class="stainmark"></div></div></div><section class="card instruction"><div class="eyebrow">Leke bakımı · ${stage + 1} / 2</div><h2>${title}</h2><p>${instruction}</p><button class="primary" onclick="${actionReady ? 'performAction()' : 'openSheet()'}">${label}</button></section><button class="hint" style="background:transparent;min-height:44px" onclick="go('book')">▤ Tarifi aç · kalite düşmez</button>${nav('care')}</section>`;
  } else if (page === 'closet') {
    html = `<section class="screen">${top(true)}<h1 class="title" style="margin-top:15px">Bakım dolabın</h1><p class="subtitle">Rafındaki ürünler ve kalan dozlar.</p><div class="closet-grid">${products.map(([id, name]) => `<button class="card closet-product" onclick="go('care');openSheet()"><img src="${art + id}.png" alt="${name}"><strong>${name}</strong><span>${stock[id]} doz</span></button>`).join('')}</div><section class="card instruction"><h2>Bir sonraki küçük iş</h2><p>Elif’in gömleğindeki kahve lekesini çıkar.</p><button class="primary" onclick="go('care')">Siparişe dön</button></section>${nav('closet')}</section>`;
  } else if (page === 'book') {
    html = `<section class="screen">${top(true)}<h1 class="title" style="margin-top:15px">Kahve lekesi</h1><p class="subtitle">Pamuk · kurumuş leke</p><section class="card instruction"><div class="eyebrow">Bakım tarifi</div><h2>Yumuşat, sonra tamponla.</h2><p>1. Gliserin uygula.<br>2. 10 dakika yumuşat.<br>3. Sıvı sabun uygula.<br>4. Hafifçe tamponla ×3.</p><p style="margin-top:14px">Sıcak su kullanma; lekeyi sabitleyebilir.</p><button class="primary" onclick="go('care')">Bakıma dön</button></section>${nav('book')}</section>`;
  } else {
    const done = stage === 1;
    html = `<section class="screen">${top(true)}${progress(done ? 3 : 2)}<div class="result"><div class="successorb">✓</div><div class="eyebrow">${done ? 'Leke bakımı tamamlandı' : 'Bakım adımı tamamlandı'}</div><h1>${done ? 'Leke çıktı!' : 'Leke yumuşadı!'}</h1><p>${done ? 'Gömlek artık yıkamaya hazırlanabilir.' : 'Şimdi sıvı sabunla nazikçe tamponlayabilirsin.'}</p><div class="card receipt"><div><span>${done ? 'Sıvı sabun' : 'Gliserin'}</span><b>−1 doz</b></div><div><span>Kalite</span><b>%100</b></div><div><span>Sıradaki</span><b>${done ? 'Yıkamaya hazırlık' : 'Sıvı sabun'}</b></div></div><button class="primary next" onclick="nextStep()">${done ? 'Siparişe dön' : 'Sonraki bakım adımı →'}</button></div>${nav('care')}</section>`;
  }
  document.getElementById('app').innerHTML = html;
}
function go(next) { closeSheet(); page = next; render(); }
function openSheet() {
  picked = null;
  document.getElementById('products').innerHTML = products.map(([id, name], i) => `<button class="product" aria-pressed="false" onclick="pick(${i},this)"><img src="${art + id}.png" alt=""><b>${name}</b><small>${stock[id]} doz · ${id === currentProduct() ? 'bu adım için' : id === 'liquid_soap' ? 'sonraki adım' : 'bu adımda kullanılmaz'}</small></button>`).join('');
  document.querySelector('.stock').textContent = 'Bakım rafından bir ürün seç.';
  document.getElementById('selectednote').textContent = 'Seçimin bu adım için kontrol edilir.';
  const button = document.getElementById('apply'); button.disabled = true; button.textContent = 'Ürünü uygula';
  const sheet = document.getElementById('sheet'); sheet.setAttribute('aria-hidden', 'false'); sheet.classList.add('open');
  document.querySelector('.close').focus({preventScroll:true});
}
function closeSheet() { const sheet = document.getElementById('sheet'); sheet.classList.remove('open'); sheet.setAttribute('aria-hidden', 'true'); }
function pick(i, element) {
  picked = i;
  document.querySelectorAll('.product').forEach(x => { x.classList.remove('selected'); x.setAttribute('aria-pressed', 'false'); });
  element.classList.add('selected'); element.setAttribute('aria-pressed', 'true');
  const [id, name] = products[i], correct = id === currentProduct();
  document.getElementById('selectednote').textContent = correct ? `${name} seçildi · uygulama sonrası ${stock[id] - 1} doz kalır.` : 'Bu ürün bu adım için uygun değil.';
  const button = document.getElementById('apply'); button.disabled = !correct || stock[id] < 1; button.textContent = correct ? `${name} uygula` : 'Başka bir ürün seç';
}
function applyProduct() {
  if (picked === null || products[picked][0] !== currentProduct() || stock[currentProduct()] < 1) return;
  stock[currentProduct()]--; actionReady = true; go('care'); showToast('Ürün uygulandı · sıradaki bakım hareketi hazır');
}
function performAction() {
  if (!actionReady) return;
  if (stage === 1 && ++taps < 3) { render(); showToast(`Nazik tampon · ${taps} / 3`); return; }
  go('result');
}
function nextStep() {
  if (stage === 0) { stage = 1; actionReady = false; go('care'); }
  else { go('home'); showToast('Leke bakımı tamamlandı · sıradaki aşama yıkamaya hazırlık'); }
}
function showToast(text) {
  const toast = document.getElementById('toast'); clearTimeout(toastTimer); toast.textContent = text; toast.classList.add('show'); toastTimer = setTimeout(() => toast.classList.remove('show'), 1800);
}
// Reproducible visual-review states; independent of real saved game progress.
function setReviewScreen(name) {
  clearTimeout(toastTimer); document.getElementById('toast').classList.remove('show');
  stock.glycerin = 2; stock.liquid_soap = 4; stage = 0; actionReady = false; taps = 0; closeSheet();
  page = name === 'home' ? 'home' : name === 'closet' ? 'closet' : name === 'result' ? 'result' : 'care';
  if (name === 'result') { stock.glycerin = 1; actionReady = true; }
  render();
  if (name === 'picker') { openSheet(); pick(0, document.querySelector('.product')); }
  window.scrollTo(0,0); document.querySelectorAll('.phone,.screen,#app').forEach(x => {x.scrollTop=0;x.scrollLeft=0;});
}
document.getElementById('sheet').addEventListener('click', event => { if (event.target.id === 'sheet') closeSheet(); });
document.addEventListener('keydown', event => { if (event.key === 'Escape') closeSheet(); });
render();

function verifyPrototypeFlow() {
  const assert = (condition, text) => { if (!condition) throw new Error(text); };
  setReviewScreen('home');
  document.querySelector('.home-hero .primary').click();
  assert(page === 'care', 'Continue must open care');
  openSheet();
  pick(2, document.querySelectorAll('.product')[2]);
  assert(document.getElementById('apply').disabled, 'Wrong product must not consume stock');
  pick(0, document.querySelectorAll('.product')[0]);
  assert(document.getElementById('selectednote').textContent.includes('1 doz'), 'Remaining dose must be accurate');
  applyProduct();
  assert(stock.glycerin === 1 && actionReady && page === 'care', 'Apply must consume one dose then open the care action');
  performAction();
  assert(page === 'result' && stage === 0, 'Softening must complete before soap');
  nextStep();
  assert(page === 'care' && currentProduct() === 'liquid_soap', 'Next must retain order and advance to soap');
  openSheet(); pick(1, document.querySelectorAll('.product')[1]); applyProduct();
  performAction(); performAction();
  assert(page === 'care' && taps === 2, 'Three dabs are required');
  performAction();
  assert(page === 'result' && stock.liquid_soap === 3, 'Result needs three dabs and one dose');
  setReviewScreen('picker'); closeSheet();
  assert(document.getElementById('sheet').getAttribute('aria-hidden') === 'true', 'Sheet state must match visibility');
  setReviewScreen('home');
  return {flow: 'pass', wrongProduct: 'blocked', doses: 'pass', sequentialActions: 'pass'};
}
