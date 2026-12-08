"use client";

import { FormEvent, useMemo, useRef, useState } from "react";
import { useSearchParams } from "next/navigation";
import { SUPABASE_URL, SUPABASE_ANON_KEY } from "@/lib/supabase";
import { WHATSAPP_NUMBER } from "@/lib/config";

const PROBLEMAS = [
  "Va lento",
  "No enciende / batería",
  "Pantalla o teclado",
  "Internet / WiFi",
  "Virus o ventanas raras",
  "Programas / configuración",
  "Otro",
];

type Equipo = { etiqueta: string; valor: string }[];

function leerEquipo(sp: URLSearchParams): Equipo | null {
  if (!sp.get("pc")) return null;
  const g = (k: string) => (sp.get(k) || "").slice(0, 120).trim();
  const disco = g("disco");
  const [libre, total] = disco.split("/");
  const filas: Equipo = [
    { etiqueta: "Equipo", valor: [g("marca"), g("modelo")].filter(Boolean).join(" ") },
    { etiqueta: "Nº de serie", valor: g("serie") },
    { etiqueta: "Procesador", valor: g("cpu") },
    { etiqueta: "Memoria RAM", valor: g("ram") ? `${g("ram")} GB` : "" },
    { etiqueta: "Disco C:", valor: total ? `${libre} GB libres de ${total} GB` : "" },
    { etiqueta: "Sistema", valor: g("so") },
    { etiqueta: "Nombre del equipo", valor: g("nombre_pc") },
    { etiqueta: "Entregado por ZORIA", valor: g("entrega") },
  ];
  return filas.filter((f) => f.valor);
}

export default function SoporteCliente() {
  const sp = useSearchParams();
  const equipo = useMemo(() => leerEquipo(new URLSearchParams(sp.toString())), [sp]);
  const [problema, setProblema] = useState<string>("");
  const [status, setStatus] = useState<"idle" | "loading" | "success" | "whatsapp" | "error">("idle");
  const abiertoEn = useRef(Date.now());

  const textoEquipo = equipo ? equipo.map((f) => `${f.etiqueta}: ${f.valor}`).join("\n") : "";

  function datos(form: HTMLFormElement) {
    const d = new FormData(form);
    return {
      nombre: String(d.get("nombre") || "").trim(),
      telefono: String(d.get("telefono") || "").trim(),
      email: String(d.get("email") || "").trim(),
      descripcion: String(d.get("descripcion") || "").trim(),
      trampa: String(d.get("web") || ""),
    };
  }

  async function enviar(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const f = datos(e.currentTarget);
    if (f.trampa || Date.now() - abiertoEn.current < 2000) return;
    setStatus("loading");
    const mensaje = [
      `Problema: ${problema || "Sin especificar"}`,
      f.descripcion,
      textoEquipo ? `\n— Datos del equipo —\n${textoEquipo}` : "",
    ]
      .filter(Boolean)
      .join("\n");
    try {
      const res = await fetch(`${SUPABASE_URL}/rest/v1/leads_web`, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          apikey: SUPABASE_ANON_KEY,
          Authorization: `Bearer ${SUPABASE_ANON_KEY}`,
          Prefer: "return=minimal",
        },
        body: JSON.stringify({
          nombre: f.nombre.slice(0, 200),
          email: f.email || "sin email",
          telefono: f.telefono.slice(0, 40),
          servicio_interes: `Soporte técnico — ${problema || "Sin especificar"}`,
          mensaje: mensaje.slice(0, 4000),
        }),
      });
      if (!res.ok) throw new Error(await res.text());
      setStatus("success");
    } catch (err) {
      console.error(err);
      setStatus("error");
    }
  }

  function porWhatsapp(form: HTMLFormElement | null) {
    if (!form) return;
    const f = datos(form);
    const texto = [
      `Hola ZORIA, soy ${f.nombre || "un cliente"}. Necesito soporte.`,
      `Problema: ${problema || "Sin especificar"}`,
      f.descripcion,
      textoEquipo ? `\nDatos del equipo:\n${textoEquipo}` : "",
    ]
      .filter(Boolean)
      .join("\n");
    const enlace = `https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(texto)}`;
    const v = window.open(enlace, "_blank");
    if (!v) window.location.href = enlace;
    setStatus("whatsapp");
  }

  const formRef = useRef<HTMLFormElement>(null);
  const input =
    "w-full rounded-xl border border-white/10 bg-white/[0.04] px-4 py-3 text-[15px] text-[#EAF6F4] placeholder:text-[#6F8A84] outline-none transition focus:border-[#2DE8C9]";

  if (status === "success" || status === "whatsapp") {
    return (
      <div className="mt-10 rounded-2xl border border-[#2DE8C9]/30 bg-[#2DE8C9]/[0.06] p-8 text-center">
        <p className="text-lg font-semibold">
          {status === "success" ? "¡Consulta enviada!" : "¡Te hemos abierto WhatsApp!"}
        </p>
        <p className="mt-2 text-[14px] text-[#8EA8A2]">
          {status === "success"
            ? "La hemos recibido con los datos de tu equipo. Te contactamos lo antes posible."
            : "Solo tienes que pulsar enviar en WhatsApp. Te respondemos nosotros mismos."}
        </p>
      </div>
    );
  }

  return (
    <div className="mt-10">
      {equipo && equipo.length > 0 && (
        <div className="mb-8 rounded-2xl border border-white/5 bg-white/[0.03] p-5">
          <p className="text-[12px] font-semibold uppercase tracking-[0.14em] text-[#2DE8C9]">
            Tu equipo · detectado automáticamente
          </p>
          <dl className="mt-4 grid gap-x-6 gap-y-2 text-[14px] sm:grid-cols-2">
            {equipo.map((f) => (
              <div key={f.etiqueta} className="flex justify-between gap-4 border-b border-white/5 pb-2">
                <dt className="text-[#6F8A84]">{f.etiqueta}</dt>
                <dd className="text-right">{f.valor}</dd>
              </div>
            ))}
          </dl>
          <p className="mt-3 text-[12px] text-[#6F8A84]">
            Estos datos solo se nos envían si mandas la consulta.
          </p>
        </div>
      )}

      <form ref={formRef} onSubmit={enviar} className="space-y-5">
        <div>
          <p className="mb-3 text-[14px] font-medium">¿Qué le pasa?</p>
          <div className="flex flex-wrap gap-2">
            {PROBLEMAS.map((p) => (
              <button
                key={p}
                type="button"
                onClick={() => setProblema(p)}
                className={`rounded-full border px-4 py-2 text-[13px] transition ${
                  problema === p
                    ? "border-[#2DE8C9] bg-[#2DE8C9] font-semibold text-[#0B1715]"
                    : "border-white/10 text-[#EAF6F4] hover:border-[#2DE8C9]/50"
                }`}
              >
                {p}
              </button>
            ))}
          </div>
        </div>

        <textarea
          name="descripcion"
          rows={4}
          placeholder="Cuéntanos con tus palabras qué ocurre y desde cuándo"
          className={input}
        />
        <div className="grid gap-4 sm:grid-cols-2">
          <input name="nombre" required placeholder="Tu nombre" className={input} />
          <input name="telefono" required type="tel" placeholder="Teléfono" className={input} />
        </div>
        <input name="email" type="email" placeholder="Email (opcional)" className={input} />
        <input name="web" tabIndex={-1} autoComplete="off" className="hidden" aria-hidden="true" />

        {status === "error" && (
          <p className="text-[14px] text-red-300">
            No se ha podido enviar. Prueba por WhatsApp o vuelve a intentarlo.
          </p>
        )}

        <div className="flex flex-col gap-3 sm:flex-row">
          <button
            type="submit"
            disabled={status === "loading"}
            className="flex-1 rounded-xl bg-[#2DE8C9] px-5 py-3.5 text-[15px] font-semibold text-[#0B1715] transition hover:bg-[#5DECD4] disabled:opacity-60"
          >
            {status === "loading" ? "Enviando…" : "Enviar consulta"}
          </button>
          <button
            type="button"
            onClick={() => porWhatsapp(formRef.current)}
            className="flex-1 rounded-xl border border-[#2DE8C9]/40 px-5 py-3.5 text-[15px] font-semibold text-[#2DE8C9] transition hover:bg-[#2DE8C9]/10"
          >
            Enviar por WhatsApp
          </button>
        </div>
      </form>
    </div>
  );
}
