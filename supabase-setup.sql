-- ============================================
-- PORTFOLIO CDG - Supabase Database Setup
-- Ejecutar en: SQL Editor de Supabase
-- ============================================

-- ============================================
-- STORAGE: Crear bucket para imágenes de proyectos
-- Ir a Storage en Supabase > New Bucket > Nombre: "portfolio-images" > Public: ON
-- Luego ejecutar esto para dar acceso público de lectura:
-- ============================================
INSERT INTO storage.buckets (id, name, public) VALUES ('portfolio-images', 'portfolio-images', true)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public read portfolio images" ON storage.objects;
CREATE POLICY "Public read portfolio images" ON storage.objects
  FOR SELECT USING (bucket_id = 'portfolio-images');

DROP POLICY IF EXISTS "Anon upload portfolio images" ON storage.objects;
CREATE POLICY "Anon upload portfolio images" ON storage.objects
  FOR INSERT WITH CHECK (bucket_id = 'portfolio-images');

DROP POLICY IF EXISTS "Anon update portfolio images" ON storage.objects;
CREATE POLICY "Anon update portfolio images" ON storage.objects
  FOR UPDATE USING (bucket_id = 'portfolio-images');

DROP POLICY IF EXISTS "Anon delete portfolio images" ON storage.objects;
CREATE POLICY "Anon delete portfolio images" ON storage.objects
  FOR DELETE USING (bucket_id = 'portfolio-images');

-- Tabla de Proyectos
CREATE TABLE IF NOT EXISTS portfolio_projects (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  image_url TEXT,
  demo_url TEXT,
  code_url TEXT,
  stack TEXT[] DEFAULT '{}',
  featured BOOLEAN DEFAULT false,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de Experiencia Laboral
CREATE TABLE IF NOT EXISTS portfolio_experience (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  company TEXT NOT NULL,
  role TEXT NOT NULL,
  period TEXT NOT NULL,
  description TEXT,
  highlights TEXT[] DEFAULT '{}',
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de Educación
CREATE TABLE IF NOT EXISTS portfolio_education (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  institution TEXT NOT NULL,
  degree TEXT NOT NULL,
  year TEXT NOT NULL,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de Blog/Artículos
CREATE TABLE IF NOT EXISTS portfolio_blog (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  category TEXT DEFAULT 'General',
  url TEXT,
  published_at DATE DEFAULT CURRENT_DATE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- Row Level Security
-- ============================================
ALTER TABLE portfolio_projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_experience ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_education ENABLE ROW LEVEL SECURITY;
ALTER TABLE portfolio_blog ENABLE ROW LEVEL SECURITY;

-- Lectura pública
DROP POLICY IF EXISTS "Public read projects" ON portfolio_projects;
CREATE POLICY "Public read projects" ON portfolio_projects FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read experience" ON portfolio_experience;
CREATE POLICY "Public read experience" ON portfolio_experience FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read education" ON portfolio_education;
CREATE POLICY "Public read education" ON portfolio_education FOR SELECT USING (true);

DROP POLICY IF EXISTS "Public read blog" ON portfolio_blog;
CREATE POLICY "Public read blog" ON portfolio_blog FOR SELECT USING (true);

-- Gestión anon (para admin sin autenticación — en producción usar auth)
DROP POLICY IF EXISTS "Anon insert projects" ON portfolio_projects;
CREATE POLICY "Anon insert projects" ON portfolio_projects FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Anon update projects" ON portfolio_projects;
CREATE POLICY "Anon update projects" ON portfolio_projects FOR UPDATE USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Anon delete projects" ON portfolio_projects;
CREATE POLICY "Anon delete projects" ON portfolio_projects FOR DELETE USING (true);

DROP POLICY IF EXISTS "Anon insert experience" ON portfolio_experience;
CREATE POLICY "Anon insert experience" ON portfolio_experience FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Anon update experience" ON portfolio_experience;
CREATE POLICY "Anon update experience" ON portfolio_experience FOR UPDATE USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Anon delete experience" ON portfolio_experience;
CREATE POLICY "Anon delete experience" ON portfolio_experience FOR DELETE USING (true);

DROP POLICY IF EXISTS "Anon insert education" ON portfolio_education;
CREATE POLICY "Anon insert education" ON portfolio_education FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Anon update education" ON portfolio_education;
CREATE POLICY "Anon update education" ON portfolio_education FOR UPDATE USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Anon delete education" ON portfolio_education;
CREATE POLICY "Anon delete education" ON portfolio_education FOR DELETE USING (true);

DROP POLICY IF EXISTS "Anon insert blog" ON portfolio_blog;
CREATE POLICY "Anon insert blog" ON portfolio_blog FOR INSERT WITH CHECK (true);

DROP POLICY IF EXISTS "Anon update blog" ON portfolio_blog;
CREATE POLICY "Anon update blog" ON portfolio_blog FOR UPDATE USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Anon delete blog" ON portfolio_blog;
CREATE POLICY "Anon delete blog" ON portfolio_blog FOR DELETE USING (true);

-- ============================================
-- Datos de ejemplo (opcional)
-- ============================================
INSERT INTO portfolio_projects (title, description, image_url, demo_url, code_url, stack, featured, sort_order) VALUES
('E-Commerce Platform', 'Plataforma de comercio electrónico completa con carrito de compras, pagos y panel de administración.', '', 'https://demo.example.com', 'https://github.com/user/ecommerce', ARRAY['React', 'Node.js', 'PostgreSQL', 'Stripe'], true, 1),
('Task Manager App', 'Aplicación de gestión de tareas con autenticación, equipos y tableros Kanban en tiempo real.', '', 'https://demo.example.com', 'https://github.com/user/taskmanager', ARRAY['TypeScript', 'Next.js', 'Supabase', 'Tailwind'], true, 2),
('API REST Blog', 'API REST completa para un blog con autenticación JWT, roles y documentación Swagger.', '', 'https://demo.example.com', 'https://github.com/user/blog-api', ARRAY['Python', 'FastAPI', 'PostgreSQL', 'Docker'], false, 3);

INSERT INTO portfolio_experience (company, role, period, description, highlights, sort_order) VALUES
('Tech Solutions S.A.', 'Desarrollador Full Stack', 'Mar 2024 — Presente', 'Desarrollo de aplicaciones web escalables para clientes enterprise.', ARRAY['Desarrollo de microservicios con Node.js y Express', 'Implementación de interfaces con React y TypeScript', 'Optimización de consultas SQL reduciendo tiempos de carga un 40%'], 1),
('Freelance', 'Desarrollador Web', 'Ene 2023 — Feb 2024', 'Diseño y desarrollo de sitios web y aplicaciones para pequeñas empresas.', ARRAY['Creación de landing pages y sitios corporativos', 'Integración con APIs de terceros (MercadoPago, WhatsApp)', 'Maquetado responsive con Figma y CSS moderno'], 2);

INSERT INTO portfolio_education (institution, degree, year, sort_order) VALUES
('Universidad Tecnológica Nacional', 'Ingeniería en Sistemas de Información', '2020 — Presente', 1),
('Platzi / Udemy', 'Certificaciones en Desarrollo Web Full Stack', '2022 — 2024', 2);

INSERT INTO portfolio_blog (title, description, category, url, published_at) VALUES
('Cómo estructurar un proyecto Node.js profesional', 'Guía paso a paso para organizar carpetas, rutas y middlewares en proyectos Node.js escalables.', 'Backend', '#', '2025-04-15'),
('React vs Next.js: ¿Cuándo usar cada uno?', 'Análisis comparativo de cuándo conviene usar React puro vs Next.js según el tipo de proyecto.', 'Frontend', '#', '2025-03-22'),
('Docker para desarrolladores: primeros pasos', 'Introducción práctica a Docker, contenedores e imágenes para devs que recién empiezan.', 'DevOps', '#', '2025-02-10');
