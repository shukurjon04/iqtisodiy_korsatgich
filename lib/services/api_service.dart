import 'package:http/http.dart' as http;
import 'package:csv/csv.dart';
import '../models/economic_model.dart';

class ApiService {
  static Future<List<EconomicModel>> fetchEconomicData() async {
    final url =
        "https://data.egov.uz/apiData/MainData/GetByFile"
        "?id=2-001-2284"
        "&fileType=2"
        "&tableType=2"
        "&lang=uz";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final csvTable =
      const CsvToListConverter().convert(response.body);

      // 1-qator — ustun nomlari, shuning uchun skip(1)
      return csvTable.skip(1).map((row) {
        return EconomicModel(
          region: row[0].toString(), // HUDUD
          value: row[1].toString(),  // KO‘RSATKICH
        );
      }).toList();
    } else {
      return [];
    }
  }
}
