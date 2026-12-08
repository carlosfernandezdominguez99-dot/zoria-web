import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Fondos de pantalla",
  description: "Descarga los fondos de pantalla de ZORIA para tu ordenador.",
  robots: { index: false, follow: false },
};

const FONDOS = [
  { id: "seda", nombre: "Seda" },
  { id: "plata", nombre: "Plata" },
  { id: "perla", nombre: "Perla" },
  { id: "contorno", nombre: "Contorno" },
  { id: "cristal", nombre: "Cristal" },
  { id: "sierra", nombre: "Sierra" },
  { id: "topografico", nombre: "Topográfico" },
  { id: "relieve", nombre: "Relieve 3D" },
  { id: "cinta", nombre: "Cinta 3D" },
  { id: "esferas", nombre: "Esferas 3D" },
  { id: "isometrico", nombre: "Isométrico 3D" },
  { id: "aurora", nombre: "Aurora" },
  { id: "bauhaus", nombre: "Bauhaus" },
  { id: "tech", nombre: "Tech" },
  { id: "estela", nombre: "Estela" },
  { id: "claro", nombre: "Claro" },
  { id: "turquesa", nombre: "Turquesa" },
  { id: "horizonte", nombre: "Horizonte" },
];

export default function FondosPage() {
  return (
    <main className="min-h-screen bg-[#0B1715] px-5 py-12 text-[#EAF6F4] sm:px-8">
      <div className="mx-auto max-w-6xl">
        <a href="/" className="text-[22px] font-black leading-none tracking-tight">
          ZORIA
        </a>

        <h1 className="mt-10 text-3xl font-semibold tracking-tight sm:text-4xl">
          Fondos de pantalla
        </h1>
        <p className="mt-3 max-w-2xl text-[15px] leading-relaxed text-[#8EA8A2]">
          Elige un fondo y descárgalo en el tamaño de tu pantalla. Después,
          abre la imagen, haz clic derecho y pulsa{" "}
          <span className="text-[#EAF6F4]">“Establecer como fondo de escritorio”</span>.
        </p>
        <p className="mt-2 max-w-2xl text-[13px] leading-relaxed text-[#6F8A84]">
          ¿No sabes qué tamaño elegir? La mayoría de portátiles de 15,6&quot; son
          16:9. Los LG gram, MacBook y muchos portátiles nuevos son 16:10.
        </p>

        <div className="mt-10 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {FONDOS.map((f) => (
            <article
              key={f.id}
              className="overflow-hidden rounded-2xl border border-white/5 bg-white/[0.03]"
            >
              {/* eslint-disable-next-line @next/next/no-img-element */}
              <img
                src={`/fondos/zoria-${f.id}-mini.jpg`}
                alt={`Fondo de pantalla ZORIA ${f.nombre}`}
                width={800}
                height={450}
                loading="lazy"
                className="aspect-video w-full object-cover"
              />
              <div className="p-4">
                <h2 className="text-[15px] font-medium">{f.nombre}</h2>
                <div className="mt-3 flex gap-2">
                  <a
                    href={`/fondos/zoria-${f.id}-16-9.png`}
                    download={`ZORIA fondo ${f.nombre} 1920x1080.png`}
                    className="flex-1 rounded-lg bg-[#2DE8C9] px-3 py-2 text-center text-[13px] font-semibold text-[#0B1715] transition hover:bg-[#5DECD4]"
                  >
                    16:9 · 1920×1080
                  </a>
                  <a
                    href={`/fondos/zoria-${f.id}-16-10.png`}
                    download={`ZORIA fondo ${f.nombre} 2560x1600.png`}
                    className="flex-1 rounded-lg border border-[#2DE8C9]/40 px-3 py-2 text-center text-[13px] font-semibold text-[#2DE8C9] transition hover:bg-[#2DE8C9]/10"
                  >
                    16:10 · 2560×1600
                  </a>
                </div>
              </div>
            </article>
          ))}
        </div>

        <p className="mt-12 text-[13px] text-[#6F8A84]">
          ¿Necesitas ayuda con tu equipo? Escríbenos al WhatsApp 614 15 12 13.
        </p>
      </div>
    </main>
  );
}
