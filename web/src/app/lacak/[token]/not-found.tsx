export default function OrderNotFound() {
  return (
    <main className="mx-auto flex min-h-screen w-full max-w-md flex-col items-center justify-center px-4 text-center">
      <div className="w-full rounded-xl border border-[#E5E7EB] bg-white p-6">
        <div className="mx-auto mb-3 flex h-12 w-12 items-center justify-center rounded-xl bg-[#DC2626]/10 text-lg font-bold text-[#DC2626]">
          404
        </div>
        <h1 className="text-base font-bold text-[#1F2937]">
          Pesanan tidak ditemukan
        </h1>
        <p className="mt-1 text-sm text-[#6B7280]">
          Periksa kembali link pelacakan yang Anda terima dari outlet laundry.
        </p>
      </div>
    </main>
  );
}
