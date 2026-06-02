class LanguageModel {
  String? sId;
  String? name;
  String? code;
  String? locale;
  String? flag;
  int? iV;

  LanguageModel(
      {required this.sId, required this.name, required this.code, required this.locale, required this.flag,
        required this.iV});

  LanguageModel.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    code = json['code'];
    locale = json['locale'];
    flag = json['flag'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['code'] = this.code;
    data['locale'] = this.locale;
    data['flag'] = this.flag;
    data['__v'] = this.iV;
    return data;
  }
}