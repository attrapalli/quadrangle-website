"use client";

import React, { useEffect, useState } from "react";
import {
  ArrowRight,
  BadgeCheck,
  Building2,
  ClipboardCheck,
  Factory,
  Hammer,
  Handshake,
  Headphones,
  Mail,
  MapPin,
  Menu,
  Paintbrush,
  PenTool,
  Phone,
  ShieldCheck,
  Timer,
  UsersRound,
  Wrench,
  X,
  Zap,
} from "lucide-react";

type Service = {
  icon: React.ElementType;
  title: string;
  short: string;
  summary: string;
  details: string[];
  includes: string[];
};

type DynamicProject = {
  name: string;
  slug: string;
  category: string;
  description: string;
  cover: string;
  images: string[];
};

const services: Service[] = [
  {
    icon: PenTool,
    title: "Design & Build",
    short: "Concept design, planning, execution and handover under one process.",
    summary:
      "We manage the complete design and build journey from initial concept to detailed design, planning, construction, testing, commissioning, handover and maintenance.",
    details: [
      "Concept Design: Requirements are gathered, ideas are sketched and feasibility is assessed.",
      "Detailed Design: Concepts are converted into drawings, plans and specifications.",
      "Planning: Scheduling, budgeting, resource allocation and risk management are completed.",
      "Construction: Execution is carried out with safety, quality checks and team coordination.",
      "Testing & Commissioning: Systems are tested and validated before handover.",
      "Handover & Maintenance: Final delivery with documentation and support planning.",
    ],
    includes: [
      "Concept Design",
      "Detailed Design",
      "Planning",
      "Construction",
      "Testing & Commissioning",
      "Handover & Maintenance",
    ],
  },
  {
    icon: Building2,
    title: "Turnkey Fit-Out & Interiors",
    short: "Complete turnkey interior solutions for corporate and domestic spaces.",
    summary:
      "Quadrangle provides full turnkey fit-out and interior execution services for offices, retail, healthcare, hospitality, showrooms, restaurants, apartments and villas.",
    details: [
      "Quadrangle provides fully comprehensive fit-out services from start to finish.",
      "Our turnkey solutions ensure speed, efficiency and seamless coordination.",
      "We support offices, retail, banking, hospitality, healthcare, showrooms, F&B, apartments and villas.",
      "We focus on high standards of design, construction and management.",
    ],
    includes: [
      "Interior Contracting",
      "Joinery Works",
      "Gypsum Plastering",
      "Specialist Painting",
      "Carpeting",
      "Light Fittings",
      "FF&E",
    ],
  },
  {
    icon: Hammer,
    title: "Construction",
    short: "Commercial and residential construction with quality workmanship.",
    summary:
      "We undertake complete construction services including planning, structural work, RCC, masonry, plastering, flooring, electrical, plumbing, finishing and renovation works.",
    details: [
      "We undertake complete construction services for commercial and residential projects.",
      "Scope includes planning, RCC, masonry, plastering, flooring, electrical, plumbing and finishing.",
      "Our focus is quality workmanship, timely completion and durable construction.",
    ],
    includes: [
      "Planning",
      "RCC",
      "Masonry",
      "Plastering",
      "Flooring",
      "Electrical",
      "Plumbing",
      "Finishing",
    ],
  },
  {
    icon: Zap,
    title: "Electrical Consulting",
    short: "Electrical design, lighting layout, value engineering and consulting.",
    summary:
      "We provide electrical system design, site lighting layout, retrofit projects, pre-construction consulting and automated lighting control solutions.",
    details: [
      "We provide electrical system planning, design support and site-level coordination.",
      "Focus areas include corporate, hospitality, education, retail and commercial infrastructure.",
      "We support pre-construction consulting, lighting retrofit and automated lighting control systems.",
    ],
    includes: [
      "Electrical System Design",
      "Lighting Layout",
      "Value Engineering",
      "Retrofit Projects",
      "Pre-Construction Consulting",
      "Automation",
    ],
  },
  {
    icon: Paintbrush,
    title: "Painting Services",
    short: "Premium interior, exterior, waterproofing and texture painting.",
    summary:
      "We provide professional painting services using Asian Paints and other trusted brands, including texture finishes, waterproof coatings, putty, primer and repainting.",
    details: [
      "We provide residential and commercial painting services using premium products.",
      "Services include interior painting, exterior painting, texture finishes, waterproof coatings and repainting.",
      "Our painting process is planned for clean finishing, durability and premium appearance.",
    ],
    includes: [
      "Interior Painting",
      "Exterior Painting",
      "Texture Finishes",
      "Waterproof Coatings",
      "Putty Works",
      "Primer",
      "Repainting",
    ],
  },
];

const reasons = [
  { icon: Factory, title: "End-to-End Execution" },
  { icon: ShieldCheck, title: "Quality Assurance" },
  { icon: Timer, title: "Timely Delivery" },
  { icon: ClipboardCheck, title: "Project Supervision" },
  { icon: Headphones, title: "After Sales Support" },
  { icon: UsersRound, title: "Professional Team" },
];

const process = [
  {
    icon: Handshake,
    title: "Consultation",
    text: "We understand your requirement, budget, timeline and expectations.",
  },
  {
    icon: PenTool,
    title: "Design",
    text: "We prepare concepts, layouts, drawings and execution planning.",
  },
  {
    icon: Wrench,
    title: "Execution",
    text: "Our team handles site work, quality checks and coordination.",
  },
  {
    icon: BadgeCheck,
    title: "Handover",
    text: "Final inspection, correction, documentation and handover.",
  },
  {
    icon: Headphones,
    title: "Support",
    text: "Post-completion assistance and maintenance guidance.",
  },
];

const clientProjectGroups = [
  {
    title: "IT & Corporate Offices",
    description: "GXS, GRAB, HP, Toyota and more corporate workspace projects.",
  },
  {
    title: "Healthcare & Hospitality",
    description:
      "Apollo Hospitals, Clinics & Diagnostics, Manipal Hospitals, Aster DM Healthcare and Care Hospitals.",
  },
  {
    title: "Residential Projects",
    description:
      "50+ residential interior and construction projects including villas, apartments and premium homes.",
  },
  {
    title: "Retail Projects",
    description:
      "Heritage, Domino’s and multiple retail commercial projects.",
  },
];

function fallbackImage() {
  return "https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?q=80&w=1200&auto=format&fit=crop";
}

export default function HomePage() {
  const [selectedService, setSelectedService] = useState<Service | null>(null);
  const [selectedProject, setSelectedProject] = useState<DynamicProject | null>(null);
  const [projects, setProjects] = useState<DynamicProject[]>([]);
  const [loadingProjects, setLoadingProjects] = useState(true);
  const [menuOpen, setMenuOpen] = useState(false);

  useEffect(() => {
    async function loadProjects() {
      try {
        const response = await fetch("/api/projects", { cache: "no-store" });
        const data = await response.json();
        setProjects(data.projects || []);
      } catch (error) {
        console.error("Failed to load projects", error);
        setProjects([]);
      } finally {
        setLoadingProjects(false);
      }
    }

    loadProjects();
  }, []);

  return (
    <main className="min-h-screen bg-[#f7f4ef] text-[#1f1a16]">
      <style jsx global>{`
        html {
          scroll-behavior: smooth;
        }

        @keyframes fadeUp {
          from {
            opacity: 0;
            transform: translateY(26px);
          }
          to {
            opacity: 1;
            transform: translateY(0);
          }
        }

        @keyframes slowZoom {
          0%, 100% {
            transform: scale(1.05);
          }
          50% {
            transform: scale(1.12);
          }
        }

        @keyframes floatSoft {
          0%, 100% {
            transform: translateY(0);
          }
          50% {
            transform: translateY(-10px);
          }
        }

        .fade-up {
          animation: fadeUp 0.9s ease both;
        }

        .slow-zoom {
          animation: slowZoom 18s ease-in-out infinite;
        }

        .float-soft {
          animation: floatSoft 5s ease-in-out infinite;
        }

        .pattern {
          background-image:
            linear-gradient(rgba(145, 98, 44, 0.06) 1px, transparent 1px),
            linear-gradient(90deg, rgba(145, 98, 44, 0.06) 1px, transparent 1px);
          background-size: 46px 46px;
        }
      `}</style>

      <header className="fixed top-0 z-50 w-full border-b border-[#91622c]/10 bg-[#f7f4ef]/88 backdrop-blur-2xl">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-5 py-4">
          <a href="#home" className="flex items-center">
            <img
              src="/quadrangle-logo-transparent.png"
              alt="Quadrangle Infra Services"
              className="h-14 w-auto object-contain md:h-16"
            />
          </a>

          <nav className="hidden items-center gap-8 text-sm font-semibold lg:flex">
            <a href="#home" className="border-b-2 border-[#91622c] pb-2 text-[#91622c]">
              Home
            </a>
            <a href="#about" className="hover:text-[#91622c]">
              About Us
            </a>
            <a href="#services" className="hover:text-[#91622c]">
              Services
            </a>
            <a href="#process" className="hover:text-[#91622c]">
              Process
            </a>
            <a href="#projects" className="hover:text-[#91622c]">
              Projects
            </a>
            <a href="#contact" className="hover:text-[#91622c]">
              Contact Us
            </a>
          </nav>

          <a
            href="#contact"
            className="hidden rounded-lg bg-[#91622c] px-6 py-3 text-sm font-bold text-white shadow-xl shadow-[#91622c]/20 transition hover:-translate-y-1 hover:bg-[#6e4319] lg:inline-flex"
          >
            Get Free Estimate <ArrowRight className="ml-2" size={16} />
          </a>

          <button
            type="button"
            onClick={() => setMenuOpen(!menuOpen)}
            className="rounded-lg border border-[#91622c]/20 p-3 lg:hidden"
          >
            {menuOpen ? <X /> : <Menu />}
          </button>
        </div>

        {menuOpen && (
          <div className="border-t border-[#91622c]/10 bg-[#f7f4ef] px-6 py-3 lg:hidden">
            {[
              ["Home", "#home"],
              ["About Us", "#about"],
              ["Services", "#services"],
              ["Process", "#process"],
              ["Projects", "#projects"],
              ["Contact Us", "#contact"],
            ].map(([label, href]) => (
              <a
                key={label}
                href={href}
                onClick={() => setMenuOpen(false)}
                className="block py-3 font-semibold"
              >
                {label}
              </a>
            ))}
          </div>
        )}
      </header>

      <section id="home" className="relative min-h-screen overflow-hidden pt-24">
        <div className="absolute inset-0 pattern opacity-60" />

        <div className="absolute inset-0">
          <div className="slow-zoom absolute inset-y-0 right-0 w-full bg-[url('/backdrop.jpg')] bg-cover bg-center opacity-95" />
          <div className="absolute inset-0 bg-gradient-to-r from-[#f7f4ef] via-[#f7f4ef]/82 to-transparent" />
          <div className="absolute inset-y-0 left-0 w-[52%] bg-[#f7f4ef]/82" />
        </div>

        <div className="relative mx-auto flex min-h-[calc(100vh-96px)] max-w-7xl items-center px-5 py-20">
          <div className="max-w-3xl fade-up">
            <p className="mb-5 text-xs font-black uppercase tracking-[0.55em] text-[#91622c] md:text-sm">
              Design • Build • Deliver
            </p>

            <h1 className="max-w-4xl text-5xl font-black leading-[1.05] tracking-tight text-[#1b1713] md:text-7xl">
              Building Spaces.
              <span className="block">Creating Futures.</span>
              <span className="block text-[#91622c]">Delivering Excellence.</span>
            </h1>

            <p className="mt-7 max-w-2xl text-base leading-8 text-slate-700 md:text-lg">
              End-to-end interiors, construction, electrical consulting and painting
              solutions with premium planning, precise execution and reliable support.
            </p>

            <div className="mt-9 flex flex-wrap gap-4">
              <a
                href="#services"
                className="rounded-lg bg-[#91622c] px-7 py-4 text-sm font-bold text-white shadow-2xl shadow-[#91622c]/20 transition hover:-translate-y-1 hover:bg-[#6e4319]"
              >
                Explore Services <ArrowRight className="ml-2 inline" size={16} />
              </a>

              <a
                href="#projects"
                className="rounded-lg border border-[#91622c]/30 bg-white/60 px-7 py-4 text-sm font-bold text-[#1b1713] backdrop-blur transition hover:-translate-y-1 hover:bg-white"
              >
                View Projects <ArrowRight className="ml-2 inline" size={16} />
              </a>
            </div>

            <div className="mt-10 grid max-w-xl grid-cols-3 gap-5">
              <div className="rounded-xl bg-white/55 p-4 shadow-sm backdrop-blur">
                <p className="text-3xl font-black text-[#91622c]">150+</p>
                <p className="mt-1 text-xs font-semibold text-slate-600">Projects</p>
              </div>
              <div className="rounded-xl bg-white/55 p-4 shadow-sm backdrop-blur">
                <p className="text-3xl font-black text-[#91622c]">14+</p>
                <p className="mt-1 text-xs font-semibold text-slate-600">Years</p>
              </div>
              <div className="rounded-xl bg-white/55 p-4 shadow-sm backdrop-blur">
                <p className="text-3xl font-black text-[#91622c]">50+</p>
                <p className="mt-1 text-xs font-semibold text-slate-600">Clients</p>
              </div>
            </div>
          </div>
        </div>
      </section>

      <section id="about" className="relative overflow-hidden bg-[#f7f4ef] py-20">
        <div className="absolute inset-0 pattern opacity-45" />
        <div className="relative mx-auto grid max-w-7xl gap-10 px-5 lg:grid-cols-[0.9fr_1.1fr]">
          <div>
            <p className="font-black uppercase tracking-widest text-[#91622c]">
              Why Quadrangle
            </p>
            <h2 className="mt-4 text-3xl font-black leading-tight md:text-4xl">
              Premium fit-out, construction and infrastructure execution.
            </h2>
          </div>

          <div className="rounded-2xl border border-[#91622c]/10 bg-white/70 p-8 shadow-xl shadow-[#91622c]/5 backdrop-blur">
            <p className="text-base leading-8 text-slate-700">
              Quadrangle Infra Services offers professional design and execution
              solutions for corporate, commercial and residential clients. Our turnkey
              approach ensures speed, efficiency and seamless coordination across all
              stages of the project.
            </p>

            <div className="mt-8 grid gap-4 sm:grid-cols-2">
              {reasons.map((item) => {
                const Icon = item.icon;
                return (
                  <div key={item.title} className="flex items-center gap-3 rounded-xl bg-[#fffaf2] p-4">
                    <Icon className="text-[#91622c]" size={22} />
                    <span className="font-bold">{item.title}</span>
                  </div>
                );
              })}
            </div>
          </div>
        </div>
      </section>

      <section id="services" className="relative overflow-hidden bg-[#fffaf2] py-20">
        <div className="absolute inset-0 pattern opacity-45" />
        <div className="relative mx-auto max-w-7xl px-5">
          <div className="text-center">
            <p className="font-black uppercase tracking-widest text-[#91622c]">
              What We Do
            </p>
            <h2 className="mt-4 text-3xl font-black md:text-4xl">Our Services</h2>
            <div className="mx-auto mt-4 h-px w-20 bg-[#91622c]" />
          </div>

          <div className="mt-12 grid gap-5 md:grid-cols-2 lg:grid-cols-5">
            {services.map((service) => {
              const Icon = service.icon;
              return (
                <div
                  key={service.title}
                  className="group flex min-h-[330px] flex-col rounded-xl border border-[#91622c]/15 bg-white/80 p-6 text-center shadow-xl shadow-[#91622c]/5 backdrop-blur transition hover:-translate-y-3 hover:bg-white hover:shadow-2xl"
                >
                  <div className="mx-auto mb-6 flex h-20 w-20 items-center justify-center rounded-full text-[#91622c] transition group-hover:scale-110 group-hover:bg-[#91622c] group-hover:text-white">
                    <Icon size={40} />
                  </div>

                  <h3 className="text-base font-black leading-tight">{service.title}</h3>

                  <p className="mt-4 text-sm leading-7 text-slate-700">{service.short}</p>

                  <button
                    type="button"
                    onClick={() => setSelectedService(service)}
                    className="mx-auto mt-auto inline-flex items-center gap-2 pt-7 text-sm font-semibold text-[#91622c]"
                  >
                    Read More <ArrowRight size={16} />
                  </button>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      <section id="process" className="relative overflow-hidden bg-[#f7f4ef] py-20">
        <div className="absolute inset-0 pattern opacity-45" />
        <div className="relative mx-auto max-w-7xl px-5">
          <div className="text-center">
            <p className="font-black uppercase tracking-widest text-[#91622c]">
              Workflow
            </p>
            <h2 className="mt-4 text-3xl font-black md:text-4xl">Our Process</h2>
            <div className="mx-auto mt-4 h-px w-20 bg-[#91622c]" />
          </div>

          <div className="relative mt-14 grid gap-10 md:grid-cols-5">
            <div className="absolute left-0 right-0 top-10 hidden border-t border-dashed border-[#91622c]/35 md:block" />

            {process.map((step, index) => {
              const Icon = step.icon;
              return (
                <div key={step.title} className="relative text-center">
                  <div className="float-soft mx-auto flex h-20 w-20 items-center justify-center rounded-full border border-[#91622c]/25 bg-[#f7f4ef] text-[#91622c] shadow-lg shadow-[#91622c]/10">
                    <Icon size={32} />
                  </div>
                  <p className="mt-4 text-sm font-black text-[#91622c]">
                    {String(index + 1).padStart(2, "0")}
                  </p>
                  <h3 className="mt-2 font-black">{step.title}</h3>
                  <p className="mx-auto mt-3 max-w-[185px] text-sm leading-6 text-slate-700">
                    {step.text}
                  </p>
                </div>
              );
            })}
          </div>
        </div>
      </section>

      <section id="projects" className="relative overflow-hidden bg-[#fffaf2] py-20">
        <div className="absolute inset-0 pattern opacity-45" />
        <div className="relative mx-auto max-w-7xl px-5">
          <div className="mb-12 text-center">
            <p className="font-black uppercase tracking-widest text-[#91622c]">
              Selected Work
            </p>
            <h2 className="mt-4 text-3xl font-black md:text-4xl">Recent Projects</h2>
            <div className="mx-auto mt-4 h-px w-20 bg-[#91622c]" />
            <p className="mx-auto mt-5 max-w-3xl text-base leading-8 text-slate-600">
              Recently completed Project.
            </p>
          </div>

          {loadingProjects ? (
            <div className="rounded-2xl bg-white/70 p-10 text-center font-semibold text-slate-600 shadow-xl">
              Loading projects...
            </div>
          ) : projects.length === 0 ? (
            <div className="rounded-2xl bg-white/70 p-10 text-center shadow-xl">
              <h3 className="text-xl font-black text-[#91622c]">No project images found</h3>
              <p className="mt-3 text-slate-600">
                Create folders like public/projects/HAL and add JPG or PNG images inside them.
              </p>
            </div>
          ) : (
            <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-3">
              {projects.map((project) => (
                <button
                  key={project.slug}
                  type="button"
                  onClick={() => setSelectedProject(project)}
                  className="group overflow-hidden rounded-2xl bg-white text-left shadow-xl shadow-[#91622c]/10 transition hover:-translate-y-2 hover:shadow-2xl"
                >
                  <div className="relative h-72 overflow-hidden bg-slate-200">
                    <img
                      src={project.cover}
                      alt={project.name}
                      className="h-full w-full object-cover transition duration-500 group-hover:scale-110"
                      onError={(event) => {
                        event.currentTarget.src = fallbackImage();
                      }}
                    />
                    <div className="absolute left-4 top-4 rounded-full bg-white/90 px-4 py-2 text-xs font-black text-[#91622c] backdrop-blur">
                      {project.images.length} Photos
                    </div>
                  </div>

                  <div className="p-6">
                    <p className="text-xs font-black uppercase tracking-widest text-[#91622c]">
                      {project.category}
                    </p>
                    <h3 className="mt-2 text-xl font-black text-[#1b1713]">
                      {project.name}
                    </h3>
                    <p className="mt-3 text-sm leading-7 text-slate-600">
                      {project.description}
                    </p>
                    <span className="mt-5 inline-flex items-center gap-2 text-sm font-bold text-[#91622c]">
                      View Gallery <ArrowRight size={16} />
                    </span>
                  </div>
                </button>
              ))}
            </div>
          )}

          <div className="mt-14 grid gap-7 md:grid-cols-2">
            {clientProjectGroups.map((group) => (
              <div
                key={group.title}
                className="rounded-xl border border-[#91622c]/15 bg-white/75 p-7 shadow-xl shadow-[#91622c]/5 backdrop-blur transition hover:-translate-y-2 hover:bg-white hover:shadow-2xl"
              >
                <h3 className="text-xl font-black text-[#91622c]">{group.title}</h3>
                <p className="mt-4 leading-8 text-slate-700">{group.description}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      <section id="contact" className="relative overflow-hidden bg-[#151515] py-20 text-white">
        <div className="absolute inset-0 pattern opacity-10" />
        <div className="relative mx-auto grid max-w-7xl gap-10 px-5 lg:grid-cols-[1fr_0.9fr]">
          <div>
            <p className="font-black uppercase tracking-widest text-[#c99137]">
              Contact Us
            </p>
            <h2 className="mt-4 text-3xl font-black leading-tight md:text-4xl">
              Start your project with Quadrangle Infra Services.
            </h2>
            <p className="mt-5 max-w-2xl text-white/70">
              Share your requirement for interiors, construction, electrical consulting or painting services.
            </p>
          </div>

          <div className="rounded-2xl border border-white/10 bg-white/5 p-8 backdrop-blur">
            <div className="space-y-5 text-base">
              <p className="flex items-center gap-3">
                <Phone /> 9019906747 / 9739221777
              </p>
              <p className="flex items-center gap-3">
                <Mail /> kishore@quadrangleinfra.com
              </p>
              <p className="flex items-center gap-3">
                <Mail /> prabhakar@quadrangleinfra.com
              </p>
              <p className="flex items-center gap-3">
                <MapPin /> No.23, 1st, C V Raman Nagar, Bangalore - 560093
              </p>
            </div>
          </div>
        </div>
      </section>

      {selectedService && (
        <div
          className="fixed inset-0 z-[9999] flex items-center justify-center bg-black/70 p-6"
          onClick={() => setSelectedService(null)}
        >
          <div
            className="max-h-[90vh] w-full max-w-4xl overflow-y-auto rounded-2xl bg-white p-8 text-slate-900 shadow-2xl"
            onClick={(event) => event.stopPropagation()}
          >
            <div className="flex items-start justify-between gap-5">
              <div>
                <p className="font-black uppercase tracking-widest text-[#91622c]">
                  Service Details
                </p>
                <h2 className="mt-2 text-2xl font-black text-[#15110d] md:text-3xl">
                  {selectedService.title}
                </h2>
              </div>
              <button
                type="button"
                onClick={() => setSelectedService(null)}
                className="rounded-full bg-slate-100 p-3 hover:bg-[#91622c] hover:text-white"
              >
                <X size={22} />
              </button>
            </div>

            <p className="mt-6 rounded-xl bg-amber-50 p-5 text-base font-semibold leading-8 text-slate-800">
              {selectedService.summary}
            </p>

            <div className="mt-7 space-y-4 text-base leading-8 text-slate-700">
              {selectedService.details.map((item) => (
                <p key={item}>{item}</p>
              ))}
            </div>

            <div className="mt-8 rounded-xl bg-slate-50 p-6">
              <h3 className="text-xl font-black text-[#15110d]">It Includes</h3>
              <div className="mt-5 grid gap-3 sm:grid-cols-2">
                {selectedService.includes.map((item) => (
                  <div key={item} className="rounded-xl bg-white p-4 font-bold text-slate-800 shadow-sm">
                    {item}
                  </div>
                ))}
              </div>
            </div>

            <div className="mt-8 flex flex-wrap gap-4">
              <a
                href="#contact"
                onClick={() => setSelectedService(null)}
                className="rounded bg-[#91622c] px-6 py-4 font-bold uppercase text-white hover:bg-[#6e4319]"
              >
                Enquire Now
              </a>
              <button
                type="button"
                onClick={() => setSelectedService(null)}
                className="rounded border border-slate-300 px-6 py-4 font-bold uppercase hover:bg-slate-100"
              >
                Close
              </button>
            </div>
          </div>
        </div>
      )}

      {selectedProject && (
        <div
          className="fixed inset-0 z-[9999] overflow-y-auto bg-black/80 p-6"
          onClick={() => setSelectedProject(null)}
        >
          <div
            className="mx-auto my-8 w-full max-w-6xl rounded-2xl bg-white shadow-2xl"
            onClick={(event) => event.stopPropagation()}
          >
            <div className="sticky top-0 z-10 flex items-center justify-between border-b bg-white/95 p-6 backdrop-blur">
              <div>
                <p className="text-sm font-black uppercase tracking-widest text-[#91622c]">
                  {selectedProject.category}
                </p>
                <h2 className="mt-1 text-3xl font-black text-[#1b1713]">
                  {selectedProject.name}
                </h2>
              </div>
              <button
                type="button"
                onClick={() => setSelectedProject(null)}
                className="rounded-full bg-slate-100 p-3 hover:bg-[#91622c] hover:text-white"
              >
                <X size={22} />
              </button>
            </div>

            <div className="grid gap-5 p-6 md:grid-cols-2">
              {selectedProject.images.map((image) => (
                <div key={image} className="overflow-hidden rounded-xl bg-slate-200 shadow">
                  <img
                    src={image}
                    alt={selectedProject.name}
                    className="h-[360px] w-full object-cover"
                    onError={(event) => {
                      event.currentTarget.src = fallbackImage();
                    }}
                  />
                </div>
              ))}
            </div>

            <div className="border-t p-6">
              <p className="text-base leading-8 text-slate-700">
                {selectedProject.description}
              </p>
              <div className="mt-6 flex flex-wrap gap-4">
                <a
                  href="#contact"
                  onClick={() => setSelectedProject(null)}
                  className="rounded bg-[#91622c] px-6 py-4 font-bold uppercase text-white hover:bg-[#6e4319]"
                >
                  Enquire Similar Project
                </a>
                <button
                  type="button"
                  onClick={() => setSelectedProject(null)}
                  className="rounded border border-slate-300 px-6 py-4 font-bold uppercase hover:bg-slate-100"
                >
                  Close
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    <div className="fixed bottom-6 right-6 z-50 flex flex-col items-end gap-3">

  {/* YouTube Icon */}
  <a
    href="https://www.youtube.com/channel/UCoRXwJTDMvDkLDKWDCDejnQ"
    target="_blank"
    className="flex h-12 w-12 items-center justify-center rounded-full bg-red-600 text-white shadow-xl hover:bg-red-700"
  >
    ▶
  </a>

  {/* WhatsApp */}
  <a
    href="https://wa.me/919019906747"
    target="_blank"
    className="rounded-full bg-green-600 px-5 py-3 text-sm font-bold text-white shadow-xl hover:bg-green-700"
  >
    WhatsApp
  </a>

</div>

      <footer className="bg-[#0b0618] px-6 py-8 text-center text-sm font-semibold text-white/80">
        © 2026 Quadrangle Infra Services. All Rights Reserved. | www.quadrangleinfra.com
      </footer>
    </main>
  );
}
