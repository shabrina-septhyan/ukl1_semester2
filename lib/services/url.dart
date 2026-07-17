final String baseUrl = "https://learn.smktelkom-mlg.sch.id/pdam";
final String appKey = "9d4772e9ee71facce0beffd9eadc67e3016160eb";

Map<String, String> getHeaders() {
  return {
    "Content-Type": "application/json",
    "Accept": "application/json",
    "APP-KEY": appKey, // 👈 Menggunakan huruf kapital sesuai kebutuhan server
  };
}