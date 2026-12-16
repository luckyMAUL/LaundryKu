import { createClient } from "@supabase/supabase-js";

export type OrderMode = "outlet" | "jemput";

export interface PublicOrderEvent {
  id: string;
  status: string;
  title: string | null;
  note: string | null;
  created_at: string;
}

export interface PublicOrderPhoto {
  id: string;
  kind: "timbangan" | "proses";
  signedUrl: string;
  created_at: string;
}

export interface PublicOrderData {
  id: string;
  code: string;
  customer_name: string;
  mode: OrderMode;
  status: string;
  service: string;
  laundry_type: string | null;
  weight_kg: number;
  rate_snapshot: number;
  delivery_fee: number;
  total: number;
  paid: boolean;
  pay_method: string | null;
  created_at: string;
  outlet_name: string;
  events: PublicOrderEvent[];
  weighingPhotos: PublicOrderPhoto[];
  processPhotos: PublicOrderPhoto[];
}

function getServerSupabase() {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!url || !serviceRoleKey) {
    return null;
  }
  return createClient(url, serviceRoleKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

export async function fetchPublicOrderByToken(
  token: string,
): Promise<PublicOrderData | null> {
  if (!token || token.length < 6) return null;

  const supabase = getServerSupabase();
  if (!supabase) return null;

  // Hanya pilih kolom aman (DILARANG mengambil/menampilkan alamat lengkap & nomor HP penuh).
  const { data: order, error } = await supabase
    .from("orders")
    .select(
      "id, code, customer_name, mode, status, service, laundry_type, weight_kg, rate_snapshot, delivery_fee, total, paid, pay_method, created_at",
    )
    .eq("public_token", token)
    .maybeSingle();

  if (error || !order) return null;

  const [eventsRes, photosRes, settingsRes] = await Promise.all([
    supabase
      .from("order_events")
      .select("id, status, title, note, created_at")
      .eq("order_id", order.id)
      .order("created_at", { ascending: true }),
    supabase
      .from("order_photos")
      .select("id, kind, storage_path, created_at")
      .eq("order_id", order.id)
      .order("created_at", { ascending: true }),
    supabase.from("settings").select("outlet_name").limit(1).maybeSingle(),
  ]);

  const rawPhotos = (photosRes.data ?? []) as Array<{
    id: string;
    kind: string;
    storage_path: string;
    created_at: string;
  }>;

  const signedMap = new Map<string, string>();
  if (rawPhotos.length > 0) {
    const paths = rawPhotos.map((p) => p.storage_path);
    const { data: signedList } = await supabase.storage
      .from("order-photos")
      .createSignedUrls(paths, 3600);

    if (signedList) {
      for (const item of signedList) {
        if (item.path && item.signedUrl) {
          signedMap.set(item.path, item.signedUrl);
        }
      }
    }
  }

  const photos: PublicOrderPhoto[] = rawPhotos
    .map((p) => {
      const url = signedMap.get(p.storage_path);
      if (!url) return null;
      return {
        id: p.id,
        kind: p.kind === "proses" ? "proses" : "timbangan",
        signedUrl: url,
        created_at: p.created_at,
      };
    })
    .filter((p): p is PublicOrderPhoto => p !== null);

  return {
    id: order.id,
    code: order.code,
    customer_name: order.customer_name,
    mode: order.mode === "jemput" ? "jemput" : "outlet",
    status: order.status,
    service: order.service,
    laundry_type: order.laundry_type ?? null,
    weight_kg: Number(order.weight_kg ?? 0),
    rate_snapshot: Number(order.rate_snapshot ?? 0),
    delivery_fee: Number(order.delivery_fee ?? 0),
    total: Number(order.total ?? 0),
    paid: Boolean(order.paid),
    pay_method: order.pay_method ?? null,
    created_at: order.created_at,
    outlet_name: settingsRes.data?.outlet_name ?? "LaundryKu",
    events: (eventsRes.data ?? []) as PublicOrderEvent[],
    weighingPhotos: photos.filter((p) => p.kind === "timbangan"),
    processPhotos: photos.filter((p) => p.kind === "proses"),
  };
}
