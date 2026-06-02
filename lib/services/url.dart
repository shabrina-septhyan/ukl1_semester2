final String baseUrl = "https://learn.smktelkom-mlg.sch.id/pdam";
final String appKey = "da90760feb89bf96e5ac0f1029fc370c9f4597ba";

Map<String, String> getHeaders() {
  return {
    "Content-Type": "application/json",
    "Accept": "application/json",
    "app-key": appKey,
  };
}