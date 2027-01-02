const root=document.documentElement;const saved=localStorage.getItem('theme');if(saved)root.dataset.theme=saved;
function toggleTheme(){const t=root.dataset.theme==='dark'?'light':'dark';root.dataset.theme=t;localStorage.setItem('theme',t)}
function filterCat(c,btn){document.querySelectorAll('nav button').forEach(b=>b.classList.remove('active'));btn.classList.add('active');
document.querySelectorAll('[data-cat]').forEach(el=>el.style.display=(c==='All'||el.dataset.cat===c)?'':'none')}
function doSearch(q){q=q.toLowerCase();document.querySelectorAll('[data-search]').forEach(el=>el.style.display=el.dataset.search.toLowerCase().includes(q)?'':'none')}
