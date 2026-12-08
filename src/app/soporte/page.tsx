import type { Metadata } from "next";
import { Suspense } from "react";
import SoporteCliente from "./SoporteCliente";

export const metadata: Metadata = {
  title: "Soporte técnico",
  description:
    "Soporte técnico de ZORIA: cuéntanos qué le pasa a tu equipo y te ayudamos.",
  robots: { index: false, follow: false },
};

const FAQ = [
  {
    p: "Mi ordenador va lento",
    r: "Reinícialo (Inicio → Apagado → Reiniciar), no solo cerrar la tapa. Si sigue lento, mira que el disco no esté casi lleno: lo ves en el acceso directo de soporte. Si el problema continúa, escríbenos.",
  },
  {
    p: "No se conecta al WiFi",
    r: "Comprueba que el modo avión está desactivado (icono de red, abajo a la derecha). Apaga y enciende el router durante 30 segundos. Si otros dispositivos sí tienen internet y el ordenador no, escríbenos.",
  },
  {
    p: "Me salen ventanas o anuncios raros",
    r: "No pulses en ellos ni llames a ningún teléfono que aparezca: ni Microsoft ni nadie te va a llamar por un aviso en pantalla. Cierra el navegador y escríbenos, lo revisamos.",
  },
  {
    p: "¿Cómo hago una copia de seguridad?",
    r: "Lo más sencillo es copiar las carpetas Documentos, Imágenes y Escritorio a un disco o pendrive externo una vez al mes. Si quieres que se haga sola en la nube, te lo dejamos configurado.",
  },
  {
    p: "La batería dura poco",
    r: "Baja el brillo de pantalla y activa el ahorro de batería (Configuración → Sistema → Energía y batería). Si notas que ha bajado mucho de repente o el portátil se calienta, escríbenos.",
  },
];

export default function SoportePage() {
  return (
    <main className="min-h-screen bg-[#0B1715] px-5 py-12 text-[#EAF6F4] sm:px-8">
      <div className="mx-auto max-w-3xl">
        <a href="/" className="text-[22px] font-black leading-none tracking-tight">
          ZORIA
        </a>

        <h1 className="mt-10 text-3xl font-semibold tracking-tight sm:text-4xl">
          Soporte técnico
        </h1>
        <p className="mt-3 text-[15px] leading-relaxed text-[#8EA8A2]">
          Cuéntanos qué le pasa a tu equipo y te respondemos nosotros mismos,
          sin bots ni esperas.
        </p>

        <Suspense fallback={<p className="mt-10 text-sm text-[#8EA8A2]">Cargando…</p>}>
          <SoporteCliente />
        </Suspense>

        <section className="mt-16">
          <h2 className="text-xl font-semibold tracking-tight">Antes de escribirnos</h2>
          <div className="mt-5 divide-y divide-white/5 rounded-2xl border border-white/5 bg-white/[0.03]">
            {FAQ.map((f) => (
              <details key={f.p} className="group px-5 py-4">
                <summary className="cursor-pointer list-none text-[15px] font-medium marker:hidden">
                  <span className="mr-2 text-[#2DE8C9] transition group-open:rotate-90 inline-block">›</span>
                  {f.p}
                </summary>
                <p className="mt-3 pl-5 text-[14px] leading-relaxed text-[#8EA8A2]">{f.r}</p>
              </details>
            ))}
          </div>
        </section>

        <section className="mt-12 flex flex-col gap-3 text-[14px] text-[#8EA8A2] sm:flex-row sm:items-center sm:justify-between">
          <p>
            ¿Quieres un fondo de pantalla de ZORIA?{" "}
            <a href="/fondos" className="font-medium text-[#2DE8C9] hover:underline">
              Descárgalo aquí
            </a>
          </p>
          <p>WhatsApp 614 15 12 13 · zoriadigital@gmail.com</p>
        </section>
      </div>
    </main>
  );
}
