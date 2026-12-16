import type { Metadata } from "next";
import Image from "next/image";
import { notFound } from "next/navigation";
import { connection } from "next/server";
import { Suspense } from "react";
import {
  fetchPublicOrderByToken,
  type OrderMode,
  type PublicOrderEvent,
} from "@/lib/supabase-server";

export const metadata: Metadata = {
  title: "Lacak Pesanan — LaundryKu",
  robots: {
    index: false,
    follow: false,
  },
};

function rupiah(v: number): string {
  return `Rp${Math.round(v).toLocaleString("id-ID")}`;
}

function kgText(v: number): string {
  return v.toFixed(1).replace(".", ",");
}

function formatDateTime(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return iso;
  return d.toLocaleString("id-ID", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

function firstNameOrDisplay(name: string): string {
  const trimmed = name.trim();
  if (!trimmed) return "Pelanggan";
  return trimmed;
}

interface TimelineStepDef {
  key: string;
  title: string;
  note: string;
}

function getSteps(mode: OrderMode): TimelineStepDef[] {
  if (mode === "outlet") {
    return [
      {
        key: "diterima_outlet",
        title: "Diterima di Outlet",
        note: "Cucian sudah ditimbang & dicatat",
      },
      {
        key: "dikerjakan",
        title: "Dikerjakan",
        note: "Proses cuci & pengeringan",
      },
      {
        key: "selesai",
        title: "Selesai",
        note: "Siap diambil di outlet",
      },
      {
        key: "diambil",
        title: "Diambil",
        note: "Pesanan sudah dibawa pelanggan",
      },
    ];
  }
  return [
    {
      key: "menunggu_dijemput",
      title: "Menunggu Dijemput",
      note: "Kurir menuju alamat Anda",
    },
    {
      key: "diterima_outlet",
      title: "Dijemput",
      note: "Cucian tiba di outlet & ditimbang",
    },
    {
      key: "dikerjakan",
      title: "Dikerjakan",
      note: "Proses cuci & pengeringan",
    },
    {
      key: "selesai",
      title: "Selesai",
      note: "Siap diantar ke alamat Anda",
    },
    {
      key: "diterima",
      title: "Diantar / Diterima",
      note: "Pesanan sudah diterima",
    },
  ];
}

function statusBadgeStyle(status: string): {
  label: string;
  bg: string;
  text: string;
} {
  switch (status) {
    case "selesai":
    case "diambil":
    case "diterima":
      return {
        label:
          status === "selesai"
            ? "Selesai"
            : status === "diambil"
              ? "Diambil"
              : "Diterima",
        bg: "bg-[#16A34A]/10",
        text: "text-[#16A34A]",
      };
    case "menunggu_dijemput":
      return {
        label: "Menunggu Dijemput",
        bg: "bg-[#F59E0B]/10",
        text: "text-[#F59E0B]",
      };
    case "diterima_outlet":
      return {
        label: "Diterima",
        bg: "bg-[#0B6FB8]/10",
        text: "text-[#0B6FB8]",
      };
    default:
      return {
        label: "Dikerjakan",
        bg: "bg-[#0B6FB8]/10",
        text: "text-[#0B6FB8]",
      };
  }
}

function payLabel(paid: boolean, method: string | null): {
  label: string;
  color: string;
} {
  if (!paid) {
    return { label: "Belum Lunas", color: "text-[#DC2626]" };
  }
  if (method === "QRIS" || method === "Transfer") {
    return {
      label: `Lunas Digital (${method})`,
      color: "text-[#16A34A]",
    };
  }
  return { label: "Lunas Tunai", color: "text-[#16A34A]" };
}

export default function TrackOrderPage({
  params,
}: {
  params: Promise<{ token: string }>;
}) {
  return (
    <Suspense fallback={<TrackingSkeleton />}>
      <TrackOrderContent params={params} />
    </Suspense>
  );
}

function TrackingSkeleton() {
  return (
    <main className="mx-auto min-h-screen w-full max-w-md px-4 py-5">
      <div className="mb-4 h-10 w-48 animate-pulse rounded-xl bg-[#E5E7EB]" />
      <div className="mb-4 h-40 animate-pulse rounded-xl bg-white border border-[#E5E7EB]" />
      <div className="mb-4 h-56 animate-pulse rounded-xl bg-white border border-[#E5E7EB]" />
    </main>
  );
}

async function TrackOrderContent({
  params,
}: {
  params: Promise<{ token: string }>;
}) {
  await connection();
  const { token } = await params;
  const order = await fetchPublicOrderByToken(token);

  if (!order) {
    notFound();
  }

  const steps = getSteps(order.mode);
  const currentStepIdx = Math.max(
    0,
    steps.findIndex((s) => s.key === order.status),
  );
  const eventByStatus = new Map<string, PublicOrderEvent>();
  for (const ev of order.events) {
    eventByStatus.set(ev.status, ev);
  }

  const badge = statusBadgeStyle(order.status);
  const pay = payLabel(order.paid, order.pay_method);
  const subtotal = Math.round(order.weight_kg * order.rate_snapshot);

  return (
    <main className="mx-auto min-h-screen w-full max-w-md px-4 py-5">
      {/* Header */}
      <header className="mb-4 flex items-center justify-between gap-2">
        <div className="flex items-center gap-3">
          <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-[#0B6FB8] text-white font-bold">
            LK
          </div>
          <div>
            <h1 className="text-base font-bold text-[#1F2937]">Lacak Pesanan</h1>
            <p className="text-xs text-[#6B7280]">{order.outlet_name}</p>
          </div>
        </div>
        <span className="rounded-full bg-[#14B8A6]/12 px-2.5 py-1 text-[11px] font-semibold text-[#14B8A6]">
          Tanpa Login
        </span>
      </header>

      {/* Ringkasan Pesanan */}
      <section className="mb-4 rounded-xl border border-[#E5E7EB] bg-white p-4">
        <div className="mb-3 flex items-start justify-between gap-2">
          <div>
            <p className="font-mono text-xs font-semibold tabular-nums text-[#0B6FB8]">
              {order.code}
            </p>
            <h2 className="text-base font-bold text-[#1F2937]">
              {firstNameOrDisplay(order.customer_name)}
            </h2>
          </div>
          <span
            className={`rounded-full px-2.5 py-1 text-xs font-semibold ${badge.bg} ${badge.text}`}
          >
            {badge.label}
          </span>
        </div>

        <div className="space-y-1.5 border-t border-[#E5E7EB] pt-3 text-sm">
          <div className="flex justify-between gap-2">
            <span className="text-[#6B7280]">Mode Layanan</span>
            <span className="font-medium text-[#1F2937]">
              {order.mode === "outlet" ? "Antar ke Outlet" : "Jemput Laundry"}
            </span>
          </div>
          <div className="flex justify-between gap-2">
            <span className="text-[#6B7280]">Layanan</span>
            <span className="font-medium text-[#1F2937]">{order.service}</span>
          </div>
          {order.laundry_type && (
            <div className="flex justify-between gap-2">
              <span className="text-[#6B7280]">Jenis Cucian</span>
              <span className="font-medium text-[#1F2937]">
                {order.laundry_type}
              </span>
            </div>
          )}
          <div className="flex justify-between gap-2">
            <span className="text-[#6B7280]">Berat</span>
            <span className="font-semibold tabular-nums text-[#1F2937]">
              {kgText(order.weight_kg)} kg
            </span>
          </div>
        </div>
      </section>

      {/* Lini Masa Progres */}
      <section className="mb-4 rounded-xl border border-[#E5E7EB] bg-white p-4">
        <h3 className="mb-3 text-sm font-bold text-[#1F2937]">
          Progres Cucian
        </h3>
        <ol className="space-y-0">
          {steps.map((step, idx) => {
            const ev = eventByStatus.get(step.key);
            const isFinal = currentStepIdx === steps.length - 1;
            const done = idx < currentStepIdx || (idx === currentStepIdx && isFinal);
            const active = idx === currentStepIdx && !isFinal;
            const last = idx === steps.length - 1;

            return (
              <li key={step.key} className="flex items-stretch gap-3">
                <div className="flex w-5 flex-col items-center">
                  <div
                    className={`flex h-5 w-5 shrink-0 items-center justify-center rounded-full border-2 text-[10px] font-bold ${
                      done
                        ? "border-[#16A34A] bg-[#16A34A] text-white"
                        : active
                          ? "border-[#0B6FB8] bg-white text-[#0B6FB8]"
                          : "border-[#E5E7EB] bg-[#F5F7FA] text-[#6B7280]"
                    }`}
                  >
                    {done ? "✓" : ""}
                  </div>
                  {!last && (
                    <div
                      className={`w-0.5 flex-1 ${
                        done ? "bg-[#16A34A]" : "bg-[#E5E7EB]"
                      }`}
                    />
                  )}
                </div>
                <div className={last ? "pb-0" : "pb-4"}>
                  <p
                    className={`text-sm font-semibold ${
                      done || active ? "text-[#1F2937]" : "text-[#6B7280]"
                    }`}
                  >
                    {ev?.title ?? step.title}
                  </p>
                  <p className="text-xs text-[#6B7280]">
                    {ev?.note ?? step.note}
                  </p>
                  {ev?.created_at && (
                    <p className="mt-0.5 text-[11px] tabular-nums text-[#6B7280]">
                      {formatDateTime(ev.created_at)}
                    </p>
                  )}
                </div>
              </li>
            );
          })}
        </ol>
      </section>

      {/* Rincian Biaya */}
      <section className="mb-4 rounded-xl border border-[#E5E7EB] bg-white p-4">
        <h3 className="mb-3 text-sm font-bold text-[#1F2937]">Rincian Biaya</h3>
        <div className="space-y-1.5 text-sm">
          <div className="flex justify-between gap-2">
            <span className="text-[#6B7280]">
              {order.service} ({kgText(order.weight_kg)} kg ×{" "}
              <span className="tabular-nums">{rupiah(order.rate_snapshot)}</span>)
            </span>
            <span className="tabular-nums font-medium">{rupiah(subtotal)}</span>
          </div>
          <div className="flex justify-between gap-2">
            <span className="text-[#6B7280]">Biaya Jemput &amp; Antar</span>
            <span className="tabular-nums font-medium">
              {rupiah(order.mode === "jemput" ? order.delivery_fee : 0)}
            </span>
          </div>
          <div className="mt-2 rounded-xl bg-[#0B6FB8]/8 p-3">
            <div className="flex items-center justify-between">
              <span className="font-bold text-[#1F2937]">Total Tagihan</span>
              <span className="text-lg font-bold tabular-nums text-[#0B6FB8]">
                {rupiah(order.total)}
              </span>
            </div>
            <div className="mt-1 flex items-center justify-between text-xs">
              <span className="text-[#6B7280]">Status Pembayaran</span>
              <span className={`font-semibold ${pay.color}`}>{pay.label}</span>
            </div>
          </div>
        </div>
      </section>

      {/* Foto Bukti Timbangan */}
      <section className="mb-4 rounded-xl border border-[#E5E7EB] bg-white p-4">
        <h3 className="mb-2.5 text-sm font-bold text-[#1F2937]">
          Foto Bukti Timbangan
        </h3>
        {order.weighingPhotos.length === 0 ? (
          <p className="text-xs text-[#6B7280]">
            Belum ada foto bukti timbangan.
          </p>
        ) : (
          <div className="grid grid-cols-2 gap-2.5">
            {order.weighingPhotos.map((p) => (
              <a
                key={p.id}
                href={p.signedUrl}
                target="_blank"
                rel="noreferrer"
                className="block overflow-hidden rounded-xl border border-[#E5E7EB]"
              >
                <Image
                  src={p.signedUrl}
                  alt="Foto bukti timbangan"
                  width={320}
                  height={160}
                  unoptimized
                  className="h-32 w-full object-cover"
                />
              </a>
            ))}
          </div>
        )}
      </section>

      {/* Foto Proses Cuci */}
      <section className="mb-6 rounded-xl border border-[#E5E7EB] bg-white p-4">
        <h3 className="mb-2.5 text-sm font-bold text-[#1F2937]">
          Foto Proses Pencucian
        </h3>
        {order.processPhotos.length === 0 ? (
          <p className="text-xs text-[#6B7280]">
            Foto proses pencucian akan tampil saat cucian dikerjakan.
          </p>
        ) : (
          <div className="grid grid-cols-2 gap-2.5">
            {order.processPhotos.map((p) => (
              <a
                key={p.id}
                href={p.signedUrl}
                target="_blank"
                rel="noreferrer"
                className="block overflow-hidden rounded-xl border border-[#E5E7EB]"
              >
                <Image
                  src={p.signedUrl}
                  alt="Foto proses pencucian"
                  width={320}
                  height={160}
                  unoptimized
                  className="h-32 w-full object-cover"
                />
              </a>
            ))}
          </div>
        )}
      </section>
    </main>
  );
}
