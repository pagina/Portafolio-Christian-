/* ============================================
   PORTFOLIO CDG — Main Script
   ============================================ */

const SUPABASE_URL = 'https://pkpmyzcolvoewlyxbchs.supabase.co';
const SUPABASE_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBrcG15emNvbHZvZXdseXhiY2hzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzg0MzY2NzAsImV4cCI6MjA5NDAxMjY3MH0.HwUlzVyPloSRG-eLmsw3cAee4PFaojNnRtMTNYFNj_E';

let supabaseClient = null;

function initSupabase() {
  if (window.supabase) {
    supabaseClient = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
    return true;
  }
  return false;
}

// ── Helper: Generate GitHub OpenGraph image from GitHub URL ──
function getGithubOgImage(githubUrl) {
  if (!githubUrl) return null;
  try {
    const url = new URL(githubUrl);
    if (url.hostname === 'github.com') {
      const path = url.pathname.replace(/^\//, '').replace(/\/$/, '');
      return `https://opengraph.githubassets.com/1/${path}`;
    }
  } catch (e) {}
  return null;
}

// ── Navbar Scroll Effect ──
const navbar = document.querySelector('.navbar');
const navToggle = document.querySelector('.nav-toggle');
const navLinks = document.querySelector('.nav-links');

window.addEventListener('scroll', () => {
  navbar.classList.toggle('scrolled', window.scrollY > 50);
});

if (navToggle) {
  navToggle.addEventListener('click', () => {
    navToggle.classList.toggle('active');
    navLinks.classList.toggle('open');
  });
}

document.querySelectorAll('.nav-links a').forEach(link => {
  link.addEventListener('click', () => {
    navToggle?.classList.remove('active');
    navLinks?.classList.remove('open');
  });
});

// ── Active Nav on Scroll ──
const sections = document.querySelectorAll('section[id]');
window.addEventListener('scroll', () => {
  const scrollY = window.scrollY + 200;
  sections.forEach(section => {
    const top = section.offsetTop;
    const height = section.offsetHeight;
    const id = section.getAttribute('id');
    const link = document.querySelector(`.nav-links a[href="#${id}"]`);
    if (link) {
      link.classList.toggle('active', scrollY >= top && scrollY < top + height);
    }
  });
});

// ── Scroll Reveal Animations ──
const revealObserver = new IntersectionObserver((entries) => {
  entries.forEach(entry => {
    if (entry.isIntersecting) {
      entry.target.classList.add('visible');
      revealObserver.unobserve(entry.target);
    }
  });
}, { threshold: 0.1, rootMargin: '0px 0px -50px 0px' });

document.querySelectorAll('.reveal').forEach(el => revealObserver.observe(el));

// ── Contact Form Validation & WhatsApp ──
const contactForm = document.getElementById('contactForm');
if (contactForm) {
  contactForm.addEventListener('submit', (e) => {
    e.preventDefault();
    let valid = true;
    const fields = contactForm.querySelectorAll('[required]');
    fields.forEach(field => {
      const group = field.closest('.form-group');
      if (!field.value.trim()) { group.classList.add('invalid'); valid = false; }
      else { group.classList.remove('invalid'); }
      if (field.type === 'email' && field.value.trim()) {
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(field.value.trim())) {
          group.classList.add('invalid'); valid = false;
        }
      }
    });
    if (valid) {
      const name = document.getElementById('name').value;
      const email = document.getElementById('email').value;
      const message = document.getElementById('message').value;
      
      const whatsappNumber = '5493513674538';
      const text = `Hola, soy ${name} (${email}).%0A%0A${message}`;
      const whatsappUrl = `https://wa.me/${whatsappNumber}?text=${text}`;
      
      window.open(whatsappUrl, '_blank');
      
      contactForm.style.display = 'none';
      document.querySelector('.form-success').classList.add('show');
      setTimeout(() => {
        contactForm.style.display = 'flex';
        contactForm.reset();
        document.querySelector('.form-success').classList.remove('show');
      }, 4000);
    }
  });
}

// ── Load Projects from Supabase ──
async function loadProjects() {
  if (!supabaseClient) return;
  try {
    const { data, error } = await supabaseClient
      .from('portfolio_projects')
      .select('*')
      .order('sort_order', { ascending: true });
    if (error) throw error;
    if (data && data.length > 0) renderProjects(data);
  } catch (err) {
    console.log('Error loading projects:', err.message);
  }
}

let allProjects = [];

function renderProjects(projects) {
  allProjects = projects;
  const grid = document.getElementById('projectsGrid');
  if (!grid) return;
  grid.innerHTML = projects.map((p, index) => {
    // Priority: image_url > GitHub OG image > placeholder
    const ogImage = getGithubOgImage(p.code_url);
    const imgSrc = p.image_url || ogImage;
    const imgHtml = imgSrc
      ? `<img src="${imgSrc}" alt="${p.title}" onerror="this.parentElement.innerHTML='<span>📁 ${p.title}</span>'">`
      : `<span>📁 ${p.title}</span>`;

    return `
    <div class="project-card reveal visible" style="cursor:pointer;" onclick="openProjectModal(${index})">
      <div class="project-img">${imgHtml}</div>
      <div class="project-body">
        <h3>${p.title}</h3>
        <p>${p.description || ''}</p>
        <div class="project-stack">
          ${(p.stack || []).map(s => `<span class="badge">${s}</span>`).join('')}
        </div>
        <div class="project-links">
          ${p.demo_url ? `<a href="${p.demo_url}" target="_blank" class="btn btn-sm btn-primary" onclick="event.stopPropagation()">Ver proyecto →</a>` : ''}
        </div>
      </div>
    </div>`;
  }).join('');
}

// ── Project Modal Logic ──
const modalOverlay = document.getElementById('projectModalOverlay');
const modalClose = document.getElementById('projectModalClose');
const modalContent = document.getElementById('projectModalContent');

function openProjectModal(index) {
  const p = allProjects[index];
  if (!p) return;
  const ogImage = getGithubOgImage(p.code_url);
  const imgSrc = p.image_url || ogImage;
  const imgHtml = imgSrc ? `<img src="${imgSrc}" alt="${p.title}" class="modal-img">` : '';

  modalContent.innerHTML = `
    ${imgHtml}
    <div class="modal-body">
      <h3>${p.title}</h3>
      <div class="project-stack">
        ${(p.stack || []).map(s => `<span class="badge">${s}</span>`).join('')}
      </div>
      <div class="modal-desc">${p.description || 'Sin descripción'}</div>
      <div class="project-links">
        ${p.demo_url ? `<a href="${p.demo_url}" target="_blank" class="btn btn-primary">Ver proyecto ↗</a>` : ''}
      </div>
    </div>
  `;
  modalOverlay.classList.add('open');
  document.body.style.overflow = 'hidden';
}

function closeProjectModal() {
  modalOverlay.classList.remove('open');
  document.body.style.overflow = '';
}

if (modalClose) modalClose.addEventListener('click', closeProjectModal);
if (modalOverlay) {
  modalOverlay.addEventListener('click', (e) => {
    if (e.target === modalOverlay) closeProjectModal();
  });
}






// ── Back to Top ──
document.querySelector('.back-to-top')?.addEventListener('click', () => {
  window.scrollTo({ top: 0, behavior: 'smooth' });
});

// ── Init ──
document.addEventListener('DOMContentLoaded', () => {
  if (initSupabase()) {
    loadProjects();
  }
});
